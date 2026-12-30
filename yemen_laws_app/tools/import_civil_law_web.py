# -*- coding: utf-8 -*-
"""استعادة مواد القانون المدني من النص المنشور، مع إبقاء بيانات المستخدم."""
from __future__ import annotations

import argparse
import re
import sqlite3
import sys
import unicodedata
from html.parser import HTMLParser
from urllib.request import Request, urlopen

from build_db import normalize_article_number

SOURCE_URL = (
    "https://www.yemenilaw.com/library/yemeni-laws/"
    "alqanun-almadani-alyamani/"
)
EXPECTED_LAST_ARTICLE = 1393
OFFICIAL_ARTICLE_61 = (
    "الصبي والصبية المميزان يختبران في رشدهما بأن يأذن لهما وليهما أو "
    "وصيهما بإدارة شيء من مالهما، ويختلف باختلاف الأحوال والظروف، "
    "وفي حالة تعذر ذلك يمكن اختبارهما بما يتقنان من مهارة تناسب طبيعة كل منهما."
)

ARTICLE_RE = re.compile(
    r"^\s*مادة\s*\(\s*([0-9٠-٩۰-۹]+)\s*\)\s*(.*)$"
)
HEADING_RE = re.compile(
    r"^\s*(الكتاب|كتاب|القسم|قسم|الباب|باب|الفصل|فصل)\s*(.*)$"
)
LEVELS = {
    "الكتاب": (1, "كتاب"), "كتاب": (1, "كتاب"),
    "القسم": (2, "قسم"), "قسم": (2, "قسم"),
    "الباب": (3, "باب"), "باب": (3, "باب"),
    "الفصل": (4, "فصل"), "فصل": (4, "فصل"),
}
BLOCK_TAGS = {
    "p", "br", "div", "li", "h1", "h2", "h3", "h4", "h5", "h6",
    "section", "article", "blockquote", "tr",
}
SKIP_TAGS = {"script", "style", "nav", "footer", "aside", "form"}


class PageText(HTMLParser):
    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.parts = []
        self.skip_depth = 0

    def handle_starttag(self, tag, attrs):
        if tag in SKIP_TAGS:
            self.skip_depth += 1
        if not self.skip_depth and tag in BLOCK_TAGS:
            self.parts.append("\n")

    def handle_endtag(self, tag):
        if tag in SKIP_TAGS and self.skip_depth:
            self.skip_depth -= 1
        if not self.skip_depth and tag in BLOCK_TAGS:
            self.parts.append("\n")

    def handle_data(self, data):
        if not self.skip_depth:
            self.parts.append(data)

    def text(self):
        return "".join(self.parts)


def normalize_label(value: str) -> str:
    value = unicodedata.normalize("NFKC", value or "")
    value = re.sub(r"[ً-ٟـ]", "", value)
    value = value.translate(str.maketrans("أإآٱى", "ااااي"))
    value = re.sub(r"[^\w]", "", value)
    return value


def download_source(url: str = SOURCE_URL) -> str:
    request = Request(
        url,
        headers={"User-Agent": "Yemen-Law-Encyclopedia/1.0 (legal text importer)"},
    )
    with urlopen(request, timeout=60) as response:
        charset = response.headers.get_content_charset() or "utf-8"
        html = response.read().decode(charset, errors="replace")
    parser = PageText()
    parser.feed(html)
    return parser.text()


def parse_articles(text: str):
    lines = [
        re.sub(r"\s+", " ", line.replace("\u00a0", " ")).strip()
        for line in text.replace("\r", "\n").split("\n")
    ]
    records = []
    current = None
    path = []
    pending_heading = None
    ignore_title_line = False

    def commit_heading(title=None):
        nonlocal pending_heading, path
        if pending_heading is None:
            return
        level, name, label, inline_title = pending_heading
        title = inline_title or title
        path = [item for item in path if item[0] < level]
        path.append((level, name, label, title))
        pending_heading = None

    def flush_article():
        nonlocal current
        if current is None:
            return
        body = "\n".join(current["body"]).strip()
        body = re.sub(r"[ \t]+", " ", body)
        body = re.sub(r"\n{3,}", "\n\n", body)
        current["body"] = body
        if body:
            records.append(current)
        current = None

    for line in lines:
        if not line:
            continue
        if any(marker in line for marker in (
            "حفظ القانون PDF", "تواصل معنا عبر واتساب", "العودة إلى فهرسة القوانين"
        )):
            continue

        article_match = ARTICLE_RE.match(line)
        heading_match = HEADING_RE.match(line)

        if article_match:
            commit_heading()
            flush_article()
            number = normalize_article_number(article_match.group(1))
            current = {
                "number": number,
                "body": [article_match.group(2).strip()] if article_match.group(2).strip() else [],
                "path": list(path),
            }
            ignore_title_line = False
            continue

        if heading_match:
            flush_article()
            commit_heading()
            token = heading_match.group(1)
            level, name = LEVELS[token]
            rest = heading_match.group(2).strip()
            label = f"{token} {rest}".strip()
            inline_title = None
            if ":" in rest:
                before, after = rest.split(":", 1)
                label = f"{token} {before}".strip()
                inline_title = after.strip() or None
            pending_heading = (level, name, label, inline_title)
            ignore_title_line = inline_title is None
            continue

        if pending_heading is not None:
            if ignore_title_line and len(line) <= 120:
                commit_heading(line)
            else:
                commit_heading()
            ignore_title_line = False
            continue

        if current is not None:
            current["body"].append(line)

    commit_heading()
    flush_article()

    # النص المنشور على الموقع هو نسخة نقلية من قانون 2002؛ استبدال المادة 61
    # يتم حصراً بالنص المعدل الذي يظهر في ملف وزارة العدل الرسمي.
    by_number = {}
    for record in records:
        number = record["number"]
        if number in by_number:
            raise ValueError(f"رقم مادة مكرر في المصدر: {number}")
        by_number[number] = record

    expected = [str(n) for n in range(1, EXPECTED_LAST_ARTICLE + 1)]
    actual = sorted(by_number, key=lambda value: int(value))
    if actual != expected:
        missing = sorted(set(expected) - set(actual), key=int)
        extra = sorted(set(actual) - set(expected), key=lambda value: (not value.isdigit(), value))
        raise ValueError(
            f"المصدر غير مكتمل: {len(actual)} مادة؛ "
            f"المفقود أولاً {missing[:20]}؛ الزائد {extra[:20]}"
        )

    by_number["61"]["body"] = OFFICIAL_ARTICLE_61
    return [by_number[str(n)] for n in range(1, EXPECTED_LAST_ARTICLE + 1)]


def map_context(conn, law_id: int, path, fallback):
    parent_id = None
    fasl_id = None
    matched = True
    for level, name, label, title in path:
        if level == 4:
            rows = conn.execute(
                "SELECT id, label FROM fusul WHERE law_id=? AND bab_id=?",
                (law_id, parent_id),
            ).fetchall()
            wanted = normalize_label(label)
            found = next((row for row in rows if normalize_label(row[1]) == wanted), None)
            if found:
                fasl_id = found[0]
            else:
                matched = False
                break
        else:
            rows = conn.execute(
                "SELECT id, label FROM abwab WHERE law_id=? AND parent_bab_id IS ? AND level=?",
                (law_id, parent_id, name),
            ).fetchall()
            wanted = normalize_label(label)
            found = next((row for row in rows if normalize_label(row[1]) == wanted), None)
            if found:
                parent_id = found[0]
                fasl_id = None
            else:
                matched = False
                break
    if matched and path:
        return (None if fasl_id is not None else parent_id, fasl_id, True)
    return (fallback[0], fallback[1], False)


def import_into_database(db_path: str, records):
    conn = sqlite3.connect(db_path)
    try:
        conn.execute("PRAGMA foreign_keys=ON")
        law = conn.execute(
            "SELECT id FROM laws WHERE name=? OR short_name=?",
            ("القانون المدني", "المدني"),
        ).fetchone()
        if not law:
            raise ValueError("لم يُعثر على سجل القانون المدني في قاعدة البيانات")
        law_id = law[0]

        existing_rows = conn.execute(
            "SELECT id, number, body, bab_id, fasl_id FROM mawad WHERE law_id=?",
            (law_id,),
        ).fetchall()
        existing = {}
        for row in existing_rows:
            number = normalize_article_number(str(row[1] or ""))
            if number in existing:
                raise ValueError(f"قاعدة البيانات تحتوي رقم مادة مكرراً: {number}")
            existing[number] = row

        conn.execute("BEGIN")
        previous_context = (None, None)
        matched_contexts = 0
        fallback_contexts = 0
        for order_num, record in enumerate(records, start=1):
            number = record["number"]
            context = map_context(conn, law_id, record["path"], previous_context)
            bab_id, fasl_id, matched = context
            if matched:
                matched_contexts += 1
                previous_context = (bab_id, fasl_id)
            else:
                fallback_contexts += 1
                if number in existing:
                    old = existing[number]
                    previous_context = (old[3], old[4])
                    bab_id, fasl_id = previous_context

            old = existing.get(number)
            if old:
                conn.execute(
                    "UPDATE mawad SET body=?, order_num=?, bab_id=?, fasl_id=? WHERE id=?",
                    (record["body"], order_num, bab_id, fasl_id, old[0]),
                )
            else:
                conn.execute(
                    "INSERT INTO mawad (law_id, fasl_id, bab_id, number, body, order_num) "
                    "VALUES (?,?,?,?,?,?)",
                    (law_id, fasl_id, bab_id, number, record["body"], order_num),
                )

        conn.execute(
            "UPDATE laws SET articles_count=? WHERE id=?",
            (len(records), law_id),
        )
        conn.execute("INSERT INTO mawad_fts(mawad_fts) VALUES ('rebuild')")
        conn.commit()

        check = conn.execute(
            "SELECT COUNT(*), COUNT(DISTINCT number), "
            "SUM(CASE WHEN trim(body)='' THEN 1 ELSE 0 END) "
            "FROM mawad WHERE law_id=?",
            (law_id,),
        ).fetchone()
        if check != (EXPECTED_LAST_ARTICLE, EXPECTED_LAST_ARTICLE, 0):
            raise ValueError(f"فشل فحص قاعدة البيانات بعد الاستيراد: {check}")
        missing = conn.execute(
            "SELECT number FROM mawad WHERE law_id=? AND CAST(number AS INTEGER) NOT BETWEEN 1 AND ?",
            (law_id, EXPECTED_LAST_ARTICLE),
        ).fetchall()
        if missing:
            raise ValueError(f"أرقام مواد غير متوقعة: {missing[:10]}")
        print(
            f"تم استيراد {len(records)} مادة للقانون المدني؛ "
            f"مطابقة سياق التقسيم: {matched_contexts}؛ "
            f"سياق احتياطي: {fallback_contexts}."
        )
        print("تم الحفاظ على معرّفات المواد الموجودة، وبالتالي تبقى المفضلة والملاحظات وسجل القراءة مرتبطة بها.")
    except Exception:
        conn.rollback()
        raise
    finally:
        conn.close()


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--db", required=True)
    parser.add_argument("--url", default=SOURCE_URL)
    args = parser.parse_args()
    text = download_source(args.url)
    records = parse_articles(text)
    import_into_database(args.db, records)


if __name__ == "__main__":
    try:
        main()
    except Exception as exc:
        print(f"::error::{exc}", file=sys.stderr)
        raise
