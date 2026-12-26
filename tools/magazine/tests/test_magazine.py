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
import voa  # noqa: E402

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
        self.assertEqual(len(texts), 26)
        self.assertEqual(article["blocks"][20], ("h2", "A new oven"))
        self.assertEqual(
            texts[22:], ["Global Voices (GV): Who helps you?", "Baker: Two people:", "my son", "my neighbour"]
        )
        self.assertEqual(texts[21], "The old oven was built by his grandfather, who came to the city in 1950. It is still warm.")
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


PAGE = """<meta content="A Farm in the City" property="og:title">"articleSection":"Science \\u0026amp; Technology"
<time pubdate="pubdate" datetime="2015-05-06T22:05:00"><div class="wsw"><div class="wsw__embed"><p>caption</p></div>
<p>One.</p><p>Two.</p><p>He said: "Three. "</p><p>Until next time … I’m Anna Matteo.</p><p>Four.</p>
<p>Bernard Shusman reported this story for VOA News. Jim Tedder adapted it for Learning English.</p>
<p>______</p><h2>Words in This Story</h2><p>farm – n.</p></div><div class="footer-toolbar">"""


class Voa(unittest.TestCase):
    def test_keeps_the_text_up_to_the_goodbye(self):
        found = voa.article("https://x/1.html", PAGE)
        self.assertEqual([t for _, t in found["blocks"]], ["One.", "Two.", 'He said: "Three."'])
        self.assertTrue(found["credit"].startswith("Bernard Shusman (2015). A Farm in the City."))

    def test_takes_nothing_that_is_not_voas(self):
        self.assertIsNone(voa.article("", PAGE.replace("VOA News", "the Associated Press")))
        self.assertIsNone(voa.article("", PAGE.replace("Two.", "She told AP about it.")))
        self.assertIsNone(voa.article("", PAGE.replace("Bernard Shusman reported this story for VOA News.", "").replace("Jim Tedder adapted it for Learning English.", "Text.")))
        words = PAGE.replace("Science \\u0026amp; Technology", "Words and Their Stories")
        self.assertIsNotNone(voa.article("", words))
        self.assertIsNone(voa.article("", words.replace("Two.", "There is a song about it.")))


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
