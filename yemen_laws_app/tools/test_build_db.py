# -*- coding: utf-8 -*-
"""Regression tests for legal article heading extraction."""
import unittest

from build_db import ARTICLE_PATTERN, append_article_chunks, normalize_article_number, parse_law


class ArticleParserTests(unittest.TestCase):
    def test_bold_markdown_heading_is_recognized(self):
        match = ARTICLE_PATTERN.match("مادة****(701) ****نص المادة")
        self.assertIsNotNone(match)
        self.assertEqual(normalize_article_number(match.group(1)), "701")
        self.assertEqual(match.group(2), "نص المادة")

    def test_arabic_indic_article_number_is_normalized(self):
        match = ARTICLE_PATTERN.match("مادة (٧٠١) نص المادة")
        self.assertIsNotNone(match)
        self.assertEqual(normalize_article_number(match.group(1)), "701")

    def test_multiple_articles_in_one_paragraph_are_split(self):
        target = {"articles": []}
        append_article_chunks(
            target,
            "مادة(700) نص المادة سبعمائة. مادة****(701) ****نص المادة سبعمائة وواحد."
        )
        self.assertEqual([a["number"] for a in target["articles"]], ["700", "701"])
        self.assertEqual(target["articles"][1]["body"], "نص المادة سبعمائة وواحد.")

    def test_parser_keeps_consecutive_bold_articles_separate(self):
        parsed = parse_law(
            "مادة(700) نص المادة سبعمائة.\n"
            "مادة****(701) ****نص المادة سبعمائة وواحد.\n"
            "مادة****(702) ****نص المادة سبعمائة واثنان."
        )
        self.assertEqual(
            [a["number"] for a in parsed["articles"]],
            ["700", "701", "702"],
        )


if __name__ == "__main__":
    unittest.main()
