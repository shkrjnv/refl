"""Run: python3 -m unittest discover tools/magazine/tests"""
import datetime
import sys
import unittest
from pathlib import Path
from unittest import mock

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
import json  # noqa: E402

import magazine  # noqa: E402

DAY = datetime.date(2026, 12, 26)
LINE = "<p>Every morning the bakers open the shop at four and put the first bread into the oven.</p>"
FEED = (HERE / "feed.xml").read_text(encoding="utf-8").replace("REPEAT", LINE * 20).encode()
SOURCE = json.loads((HERE.parent / "sources.json").read_text(encoding="utf-8"))["feeds"][0]


def read(feed=FEED, seen=()):
    with mock.patch.object(magazine, "fetch", return_value=feed):
        return list(magazine.from_feed(SOURCE, SOURCE["sections"][3], set(seen), DAY))


class Feed(unittest.TestCase):
    def test_keeps_the_text_and_names_the_author(self):
        [article] = read()
        texts = [t for _, t in article["blocks"]]
        self.assertEqual(len(texts), 22)
        self.assertEqual(article["blocks"][20], ("h2", "A new oven"))
        self.assertEqual(texts[-1], "The old oven was built by his grandfather, who came to the city in 1950. It is still warm.")
        self.assertEqual(
            article["credit"],
            "Nodira Karimova (2026). The bakers who open at four. Global Voices, 20 December 2026.",
        )

    def test_skips_what_was_out_and_what_is_old(self):
        self.assertEqual(read(seen=["https://globalvoices.org/2026/12/20/bakers/"]), [])
        self.assertEqual(read(FEED.replace(b"Dec 2026", b"Mar 2026")), [])

    def test_stops_when_the_feed_changes(self):
        with self.assertRaises(ValueError):
            read(FEED.replace(b"gv-rss-footer", b"new-footer"))


class Refusal(unittest.TestCase):
    known = magazine.catalogue()

    def refuse(self, text, title="A title"):
        return magazine.refusal({"title": title, "blocks": [("p", text)]}, self.known)

    def test_length_subject_and_difficulty(self):
        plain = "The bakers open the shop at four and put the first bread into the oven. " * 20
        self.assertIsNone(self.refuse(plain))
        self.assertIn("words", self.refuse("Too short."))
        self.assertIn("suicide", self.refuse(plain + "suicide"))
        self.assertIn("subject", self.refuse(plain + "war soldiers prison"))
        self.assertIn("title", self.refuse(plain, "The war is over"))
        self.assertIn("too hard", self.refuse(plain + "epistemological hermeneutics " * 40))


if __name__ == "__main__":
    unittest.main()
