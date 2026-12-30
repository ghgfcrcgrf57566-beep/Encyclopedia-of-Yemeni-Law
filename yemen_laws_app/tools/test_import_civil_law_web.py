# -*- coding: utf-8 -*-
import unittest

from import_civil_law_web import PageText, parse_articles


class CivilLawWebImportTests(unittest.TestCase):
    def test_html_text_preserves_article_paragraphs(self):
        parser = PageText()
        parser.feed(
            "<html><body><p>مادة(1) نص المادة الأولى.</p>"
            "<p>مادة(2) نص المادة الثانية.</p></body></html>"
        )
        self.assertIn("مادة(1)", parser.text())
        self.assertIn("مادة(2)", parser.text())

    def test_complete_sequence_and_official_article_61_override(self):
        source = "\n".join(
            f"مادة({number}) النص الأصلي للمادة رقم {number}."
            for number in range(1, 1394)
        )
        records = parse_articles(source)
        self.assertEqual(len(records), 1393)
        self.assertEqual(records[0]["number"], "1")
        self.assertEqual(records[-1]["number"], "1393")
        self.assertIn("الصبي والصبية المميزان", records[60]["body"])
        self.assertIn("تناسب طبيعة كل منهما", records[60]["body"])
        self.assertNotIn("النص الأصلي للمادة رقم 61", records[60]["body"])

    def test_structural_headings_are_not_added_to_article_body(self):
        source = (
            "الكتاب الأول\nالأحكام العامة\n"
            "مادة(1) نص المادة الأولى.\n"
            "الباب الثاني\nتنازع القوانين\n"
            "مادة(2) نص المادة الثانية."
        )
        # This fixture is intentionally expanded to the complete statutory
        # sequence because the production importer rejects incomplete sources.
        source += "\n" + "\n".join(
            f"مادة({number}) نص المادة رقم {number}."
            for number in range(3, 1394)
        )
        records = parse_articles(source)
        self.assertNotIn("الكتاب الأول", records[0]["body"])
        self.assertNotIn("الباب الثاني", records[1]["body"])


if __name__ == "__main__":
    unittest.main()
