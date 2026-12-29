# -*- coding: utf-8 -*-
"""build_db.py - بناء قاعدة بيانات القوانين اليمنية."""
import argparse
import os
import re
import shutil
import sqlite3
import subprocess
import sys
import zipfile

TATWEEL = "\u0640"

LAW_ORDER = [
    ("قانون اراضي وعقارات الدولة.docx", "قانون أراضي وعقارات الدولة", "أراضي وعقارات الدولة", "مدني"),
    ("قانون التحكيم.docx", "قانون التحكيم", "التحكيم", "تحكيم"),
    ("قانون الجرائم والعقوبات العسكرية.docx", "قانون الجرائم والعقوبات العسكرية", "الجرائم والعقوبات العسكرية", "جزائي"),
    ("قانون المرور اليمني.docx", "قانون المرور اليمني", "المرور", "مرور"),
    ("قانون الوقف الشرعي.docx", "قانون الوقف الشرعي", "الوقف الشرعي", "وقف"),
    ("قانون تنظيم السجون.docx", "قانون تنظيم مصلحة السجون", "السجون", "جزائي"),
    ("قانون تنظيم مهنة المحاماة.docx", "قانون تنظيم مهنة المحاماة", "المحاماة", "إداري"),
    ("قانون مزاولة المهن الطبية.docx", "قانون مزاولة المهن الطبية والصيدلانية", "المهن الطبية", "إداري"),
]
HEADING_PATTERNS = [
    (re.compile(r"^(الكتاب|كتاب)\b(.*)$"), 1, "كتاب"),
    (re.compile(r"^(القسم|قسم)\b(.*)$"), 2, "قسم"),
    (re.compile(r"^(الباب|باب)\b(.*)$"), 3, "باب"),
    (re.compile(r"^(الفصل|فصل)\b(.*)$"), 4, "فصل"),
]

# يدعم الأرقام العربية/الهندية وعناوين المواد التي أضاف محرر Word
# حولها علامات Markdown مثل: مادة****(701) ****نص المادة.
ARTICLE_NUMBER = r"([0-9٠-٩۰-۹]+(?:\s*مكرر)?)"
ARTICLE_PATTERN = re.compile(
    rf"^(?:ال)?ماد[ةه]\s*(?:\*{{1,4}}\s*)*\(\s*{ARTICLE_NUMBER}\s*\)"
    rf"\s*(?:\*{{1,4}}\s*)*[:\-\.]?\s*(.*)$"
)
ARTICLE_START_PATTERN = re.compile(
    rf"(?:^|\s)(?:ال)?ماد[ةه]\s*(?:\*{{1,4}}\s*)*"
    rf"\(\s*[0-9٠-٩۰-۹]+(?:\s*مكرر)?\s*\)"
)

ARABIC_DIGITS = str.maketrans("٠١٢٣٤٥٦٧٨٩۰۱۲۳۴۵۶۷۸۹", "01234567890123456789")


def normalize_article_number(value: str) -> str:
    """توحيد الأرقام دون تغيير لاحقة (مكرر)."""
    return value.translate(ARABIC_DIGITS).strip()


def clean_text(raw: str) -> str:
    raw = raw.replace(TATWEEL, "")
    raw = raw.replace("\r\n", "\n").replace("\r", "\n")
    return raw


def normalize_spaces(text: str) -> str:
    text = text.replace("\u00a0", " ")
    text = re.sub(r"[ \t]+", " ", text)
    return text.strip()


def strip_markdown(p: str) -> str:
    p = p.strip()
    p = re.sub(r"^\*\*(.*)\*\*$", r"\1", p)
    return p.strip()


def read_file_text(path: str) -> str:
    if zipfile.is_zipfile(path):
        try:
            out = subprocess.run(
                ["pandoc", "-t", "plain", "--wrap=none", path],
                capture_output=True,
                text=True,
                check=True,
            )
            return out.stdout
        except Exception as e:
            print(f"  تحذير: تعذر استخراج {path} عبر pandoc: {e}", file=sys.stderr)
    with open(path, encoding="utf-8", errors="replace") as fh:
        return fh.read()


def split_paragraphs(text: str):
    """يفصل الفقرات والمواد والعناوين حتى بدون أسطر فارغة بين المواد."""
    lines = clean_text(text).split("\n")
    parts = []
    buffer = []

    def flush():
        if buffer:
            value = strip_markdown(normalize_spaces(" ".join(buffer)))
            if value:
                parts.append(value)
            buffer.clear()

    for raw_line in lines:
        line = normalize_spaces(raw_line)
        if not line:
            flush()
            continue

        is_heading = any(rx.match(line) for rx, _, _ in HEADING_PATTERNS)
        is_article = bool(ARTICLE_PATTERN.match(line))

        if (is_heading or is_article) and buffer:
            flush()

        buffer.append(line)

    flush()
    return parts


def match_heading(p: str):
    p = normalize_spaces(p)
    if len(p) > 120 or "ماد" in p[:8]:
        return None
    for rx, level, name in HEADING_PATTERNS:
        m = rx.match(p)
        if m:
            rest = m.group(2).strip()
            if rest and not rest.startswith("ال") and not rest.startswith("تمهيدي"):
                continue
            label = p
            title = None
            if ":" in p:
                label, title = p.split(":", 1)
                label = label.strip()
                title = title.strip() or None
            return level, name, label, title
    return None


def append_article_chunks(target, text: str):
    """يستخرج جميع المواد من النص، حتى إذا وجدت عدة مواد في فقرة واحدة."""
    matches = list(ARTICLE_START_PATTERN.finditer(text))
    if not matches:
        return False

    for index, match in enumerate(matches):
        start = match.start()
        end = matches[index + 1].start() if index + 1 < len(matches) else len(text)
        chunk = text[start:end].strip()
        article = ARTICLE_PATTERN.match(chunk)
        if not article:
            continue
        body = article.group(2).strip()
        target["articles"].append({
            "number": normalize_article_number(article.group(1)),
            "body": body,
        })
    return True


def parse_law(text: str):
    paragraphs = split_paragraphs(text)
    root = {
        "level": 0,
        "name": "root",
        "label": None,
        "title": None,
        "children": [],
        "articles": [],
    }
    stack = [root]
    started = False
    i = 0

    while i < len(paragraphs):
        p = paragraphs[i]
        heading = match_heading(p)

        if heading:
            started = True
            level, name, label, title = heading

            if title is None and i + 1 < len(paragraphs):
                nxt = paragraphs[i + 1]
                if not match_heading(nxt) and not ARTICLE_PATTERN.match(nxt) and len(nxt) < 120:
                    title = nxt
                    i += 1

            while len(stack) > 1 and stack[-1]["level"] >= level:
                stack.pop()

            node = {
                "level": level,
                "name": name,
                "label": label,
                "title": title,
                "children": [],
                "articles": [],
            }
            stack[-1]["children"].append(node)
            stack.append(node)

            # قد يكون عنوان التقسيم ملتصقًا بالمادة الأولى.
            if ARTICLE_START_PATTERN.search(p):
                append_article_chunks(stack[-1], p)
            i += 1
            continue

        article_matches = list(ARTICLE_START_PATTERN.finditer(p))
        if article_matches:
            started = True
            append_article_chunks(stack[-1], p)
            i += 1
            continue

        if not started:
            i += 1
            continue

        # النص اللاحق للمادة الحالية يُضاف إليها.
        if stack[-1]["articles"]:
            stack[-1]["articles"][-1]["body"] += "\n" + p
        i += 1

    return root


def insert_law_tree(conn, law_id, node, parent_bab_id, current_bab_id, current_fasl_id, order_counter):
    cur = conn.cursor()

    for art in node["articles"]:
        order_counter[0] += 1
        cur.execute(
            "INSERT INTO mawad (law_id, fasl_id, bab_id, number, body, order_num) VALUES (?,?,?,?,?,?)",
            (
                law_id,
                current_fasl_id,
                current_bab_id if current_fasl_id is None else None,
                art["number"],
                art["body"],
                order_counter[0],
            ),
        )

    for child in node["children"]:
        order_counter[0] += 1
        if child["level"] in (1, 2, 3):
            cur.execute(
                "INSERT INTO abwab (law_id, parent_bab_id, level, label, title, order_num) VALUES (?,?,?,?,?,?)",
                (
                    law_id,
                    parent_bab_id,
                    child["name"],
                    child["label"],
                    child["title"],
                    order_counter[0],
                ),
            )
            new_bab_id = cur.lastrowid
            insert_law_tree(conn, law_id, child, new_bab_id, new_bab_id, None, order_counter)
        elif child["level"] == 4:
            cur.execute(
                "INSERT INTO fusul (law_id, bab_id, label, title, order_num) VALUES (?,?,?,?,?)",
                (
                    law_id,
                    current_bab_id,
                    child["label"],
                    child["title"],
                    order_counter[0],
                ),
            )
            new_fasl_id = cur.lastrowid
            insert_law_tree(conn, law_id, child, parent_bab_id, current_bab_id, new_fasl_id, order_counter)


SCHEMA = """
CREATE TABLE laws (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    short_name TEXT,
    category TEXT,
    order_num INTEGER,
    articles_count INTEGER DEFAULT 0
);
CREATE TABLE abwab (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    law_id INTEGER NOT NULL REFERENCES laws(id) ON DELETE CASCADE,
    parent_bab_id INTEGER REFERENCES abwab(id) ON DELETE CASCADE,
    level TEXT,
    label TEXT,
    title TEXT,
    order_num INTEGER
);
CREATE TABLE fusul (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    law_id INTEGER NOT NULL REFERENCES laws(id) ON DELETE CASCADE,
    bab_id INTEGER REFERENCES abwab(id) ON DELETE CASCADE,
    label TEXT,
    title TEXT,
    order_num INTEGER
);
CREATE TABLE mawad (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    law_id INTEGER NOT NULL REFERENCES laws(id) ON DELETE CASCADE,
    fasl_id INTEGER REFERENCES fusul(id) ON DELETE CASCADE,
    bab_id INTEGER REFERENCES abwab(id) ON DELETE CASCADE,
    number TEXT,
    body TEXT NOT NULL,
    order_num INTEGER
);
CREATE TABLE favorites (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    mada_id INTEGER NOT NULL REFERENCES mawad(id) ON DELETE CASCADE,
    created_at TEXT DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(mada_id)
);
CREATE TABLE article_notes (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    mada_id INTEGER NOT NULL REFERENCES mawad(id) ON DELETE CASCADE,
    note_text TEXT NOT NULL,
    updated_at TEXT DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(mada_id)
);
CREATE TABLE reading_history (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    mada_id INTEGER NOT NULL REFERENCES mawad(id) ON DELETE CASCADE,
    opened_at TEXT DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE search_history (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    query TEXT NOT NULL,
    searched_at TEXT DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE feedback_notes (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    body TEXT NOT NULL,
    created_at TEXT DEFAULT CURRENT_TIMESTAMP,
    sent INTEGER DEFAULT 0
);
CREATE VIRTUAL TABLE mawad_fts USING fts5(body, number, content='mawad', content_rowid='id');
CREATE TRIGGER mawad_ai AFTER INSERT ON mawad BEGIN
    INSERT INTO mawad_fts(rowid, body, number) VALUES (new.id, new.body, new.number);
END;
CREATE INDEX idx_abwab_law ON abwab(law_id);
CREATE INDEX idx_abwab_parent ON abwab(parent_bab_id);
CREATE INDEX idx_fusul_law ON fusul(law_id);
CREATE INDEX idx_fusul_bab ON fusul(bab_id);
CREATE INDEX idx_mawad_law ON mawad(law_id);
CREATE INDEX idx_mawad_fasl ON mawad(fasl_id);
CREATE INDEX idx_mawad_bab ON mawad(bab_id);
"""


def _remove_existing_law(conn, law_id: int):
    cur = conn.cursor()
    # نحذف الجداول التابعة يدويًا لأن بعض قواعد البيانات القديمة لم تُنشأ
    # مع تفعيل foreign_keys، ثم نعيد بناء فهرس FTS في النهاية.
    cur.execute("DELETE FROM favorites WHERE mada_id IN (SELECT id FROM mawad WHERE law_id=?)", (law_id,))
    cur.execute("DELETE FROM article_notes WHERE mada_id IN (SELECT id FROM mawad WHERE law_id=?)", (law_id,))
    cur.execute("DELETE FROM reading_history WHERE mada_id IN (SELECT id FROM mawad WHERE law_id=?)", (law_id,))
    cur.execute("DELETE FROM mawad WHERE law_id=?", (law_id,))
    cur.execute("DELETE FROM fusul WHERE law_id=?", (law_id,))
    cur.execute("DELETE FROM abwab WHERE law_id=?", (law_id,))
    cur.execute("DELETE FROM laws WHERE id=?", (law_id,))
    conn.commit()


def build(src_dir: str, out_path: str, base_db: str | None = None):
    if base_db:
        if not os.path.exists(base_db):
            raise FileNotFoundError(f"قاعدة الأساس غير موجودة: {base_db}")
        if os.path.abspath(base_db) != os.path.abspath(out_path):
            os.makedirs(os.path.dirname(os.path.abspath(out_path)), exist_ok=True)
            shutil.copy2(base_db, out_path)
        conn = sqlite3.connect(out_path)
        conn.execute("PRAGMA foreign_keys=OFF")
        print(f"تم استخدام قاعدة الأساس: {base_db}")
    else:
        if os.path.exists(out_path):
            os.remove(out_path)
        conn = sqlite3.connect(out_path)
        conn.executescript(SCHEMA)
        conn.commit()

    cur = conn.cursor()
    cur.execute("SELECT COALESCE(MAX(order_num), 0) FROM laws")
    next_order = cur.fetchone()[0]

    for filename, display_name, short_name, category in LAW_ORDER:
        path = os.path.join(src_dir, filename)
        if not os.path.exists(path):
            print(f"تحذير: الملف غير موجود، سيتم تخطيه: {filename}", file=sys.stderr)
            continue

        print(f"معالجة: {display_name}")
        raw = clean_text(read_file_text(path))
        tree = parse_law(raw)

        cur.execute(
            "SELECT id, order_num FROM laws WHERE name=? OR short_name=?",
            (display_name, short_name),
        )
        existing = cur.fetchone()

        if existing:
            law_id, law_order = existing
            print(f"     -> استبدال النسخة السابقة مع الحفاظ على ترتيبها ({law_order})")
            _remove_existing_law(conn, law_id)
            order = law_order
        else:
            next_order += 1
            order = next_order

        cur.execute(
            "INSERT INTO laws (name, short_name, category, order_num, articles_count) VALUES (?,?,?,?,0)",
            (display_name, short_name, category, order),
        )
        law_id = cur.lastrowid
        conn.commit()

        counter = [0]
        insert_law_tree(conn, law_id, tree, None, None, None, counter)
        conn.commit()

        cur.execute("SELECT COUNT(*) FROM mawad WHERE law_id=?", (law_id,))
        count = cur.fetchone()[0]
        cur.execute("UPDATE laws SET articles_count=? WHERE id=?", (count, law_id))
        conn.commit()
        print(f"     -> {count} مادة")
        if count == 0:
            print(f"     تحذير: لم يتم استخراج أي مادة من {filename}", file=sys.stderr)

        # فحوص جودة تمنع تمرير سجلات فارغة أو أرقام مكررة/نصوص بديلة بصمت.
        cur.execute(
            "SELECT number, body FROM mawad WHERE law_id=? ORDER BY order_num",
            (law_id,),
        )
        imported_articles = cur.fetchall()
        empty_numbers = [number for number, body in imported_articles if not (body or "").strip()]
        seen_numbers = set()
        duplicate_numbers = []
        for number, _body in imported_articles:
            normalized = normalize_article_number(str(number or ""))
            if normalized in seen_numbers:
                duplicate_numbers.append(normalized)
            seen_numbers.add(normalized)
        placeholder_numbers = [
            number for number, body in imported_articles
            if re.search(r"(?:×{2,}|\\bX{3,}\\b|TODO|PLACEHOLDER)", body or "", re.IGNORECASE)
        ]
        if empty_numbers:
            print(f"     تحذير: {len(empty_numbers)} مادة بلا متن: {empty_numbers[:20]}", file=sys.stderr)
        if duplicate_numbers:
            print(f"     تحذير: أرقام مواد مكررة: {duplicate_numbers[:20]}", file=sys.stderr)
        if placeholder_numbers:
            print(f"     تحذير: مواد تحتوي علامات/نصوصًا بديلة: {placeholder_numbers[:20]}", file=sys.stderr)

    conn.commit()
    conn.execute("INSERT INTO mawad_fts(mawad_fts) VALUES ('rebuild')")
    conn.commit()
    conn.close()
    print(f"\nتم تحديث قاعدة البيانات: {out_path}")


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--src", required=True, help="مجلد يحتوي ملفات القوانين")
    ap.add_argument("--out", default="app_database.db", help="مسار ملف قاعدة البيانات الناتج")
    ap.add_argument(
        "--base-db",
        default=None,
        help="قاعدة بيانات سابقة تُحافظ على القوانين القديمة وتُحدّث/تضيف القوانين من LAW_ORDER",
    )
    args = ap.parse_args()
    build(args.src, args.out, args.base_db)
