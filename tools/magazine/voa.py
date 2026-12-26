#!/usr/bin/env python3
"""Articles of VOA Learning English for the magazine.

VOA stopped writing new ones in March 2025, but its archive is large and easy
to read (A2–B1). Its own texts are in the public domain; what came from news
agencies is not, so an article that names one anywhere is left out.

`voa.tsv` is the list of articles that may be published. It is made once from
saved pages and its titles are read by a person or by Claude; the daily job
only takes the next ones. To add articles:

    voa.py <folder with saved pages>    # prints rows for voa.tsv

A saved page is the address on the first line and the HTML after it.
"""
import html
import re
import sys
from pathlib import Path

import magazine

NAME = "VOA Learning English"
TERMS = "https://learningenglish.voanews.com/p/6861.html"
SECTIONS = {
    "Science & Technology": {"en": "Science", "ru": "Наука", "uz": "Fan"},
    "Environment & Science": {"en": "Science", "ru": "Наука", "uz": "Fan"},
    "Health & Lifestyle": {"en": "Health", "ru": "Здоровье", "uz": "Salomatlik"},
    "Arts & Culture": {"en": "Culture", "ru": "Культура", "uz": "Madaniyat"},
    "Education": {"en": "Education", "ru": "Учёба", "uz": "Taʼlim"},
    "Words and Their Stories": {"en": "Words", "ru": "Слова", "uz": "Soʻzlar"},
    "America's National Parks": {"en": "Travel", "ru": "Путешествия", "uz": "Sayohat"},
    "People In America": {"en": "People", "ru": "Люди", "uz": "Odamlar"},
    "U.S. History": {"en": "History", "ru": "История", "uz": "Tarix"},
    "All About America": {"en": "People", "ru": "Люди", "uz": "Odamlar"},
    "As It Is": {"en": "World", "ru": "Мир", "uz": "Dunyo"},
}
# Owners of texts, pictures and interviews that VOA used but does not own.
FOREIGN = re.compile(
    r"\bAP\b|Associated Press|Reuters|\bAFP\b|Agence France|The Conversation|\bCNN\b|\bBBC\b|Radio Free|RFE/RL|"
    r"Kaiser Health|New York Times|Washington Post|Bloomberg|National Geographic|Academy of Achievement"
)
DROP = {"wsw__embed", "media-pholder", "c-mmp", "wsw__embed-quote", "infographic", "quiz", "region", "comments"}
END = re.compile(r"^(_{3,}|Words in Th(is|e|ese) Stor)", re.IGNORECASE)
# Read aloud at the end of a programme, or pointing at what the reader lacks.
NOT_TEXT = re.compile(
    r"^(And )?I[’']?m [\w .\-]{3,40}\.?( And I[’']?m [\w .\-]{3,40}\.?)?$|^(Now,? )?(it[’']?s )?your turn|"
    r"write to us|comments? section|Facebook page|"
    r"(read|listen|watch|click|download).{0,40}(here|below|audio|video)|From VOA Learning English, this is",
    re.IGNORECASE,
)
# The presenter says goodbye. After it come only the makers, the word list and,
# in "Words and Their Stories", lines of a song, which has another owner.
GOODBYE = re.compile(r"(^|[.!?…] ?)(And )?(Until next time, )?I[’']?m [A-Z][\w.\-’']+ [A-Z][\w.\-’']+")
SONG = re.compile(r"\b(songs?|sings?|sang|sung|singing|singers?|lyrics?)\b|♪|\(MUSIC\)|^\([^)]*[“\"][^)]*\)$", re.IGNORECASE)
BYLINE = re.compile(r"\b(wrote|adapted|reported|produced|edit(ed|or))\b.{0,120}", re.IGNORECASE)


def read(page: str) -> dict | None:
    """The article of a page, or None when it has no text that we can use."""
    title = re.search(r'<meta content="([^"]*)" property="og:title"', page)
    section = re.search(r'"articleSection":"([^"]*)"', page)
    date = re.search(r'<time[^>]*datetime="(\d{4})-(\d{2})-(\d{2})', page)
    start = page.find('<div class="wsw">')
    if not (title and section and date and start >= 0):
        return None
    if FOREIGN.search(re.sub(r"<[^>]+>", " ", page[start : page.find('class="footer-toolbar"', start)])):
        return None
    kind = html.unescape(section[1].encode().decode("unicode_escape"))
    if html.unescape(kind) not in SECTIONS:
        return None
    parser = magazine.Blocks(DROP)
    parser.feed(page[start : page.find('class="footer-toolbar"', start)].rsplit("<", 1)[0])
    parser.close()
    blocks, byline, over = [], "", False
    for n, (tag, text) in enumerate(parser.blocks):
        if END.search(text):
            break
        if len(text) < 220 and BYLINE.search(text) and re.search(r"VOA|Learning English|story|report|article", text):
            byline = text
            continue
        over = over or (n >= len(parser.blocks) / 3 and bool(GOODBYE.search(text)))
        if not over and not NOT_TEXT.search(text):
            blocks.append((tag, text))
    if SECTIONS[html.unescape(kind)]["en"] == "Words" and any(SONG.search(text) for _, text in blocks):
        return None
    author = re.search(r"^([A-Z][\w.\-’']+(?: [A-Z][\w.\-’']+){1,3})\b.{0,30}(wrote|reported|adapted|produced)", byline)
    return {
        "title": " ".join(html.unescape(title[1]).split()),
        "section": SECTIONS[html.unescape(kind)],
        "blocks": magazine.without_loose_headings(blocks),
        "year": date[1],
        "author": author[1] if author else NAME,
        # Without the line about the author there is no telling whose text it is.
        "ours": bool(byline),
    }


def article(url: str, page: str) -> dict | None:
    """What the magazine needs, as from the other sources."""
    found = read(page)
    if not found or not found["ours"]:
        return None
    return found | {
        "url": url,
        "credit": f"{found['author']} ({found['year']}). {found['title']}. {NAME}, learningenglish.voanews.com.",
        "licence": "Public domain",
        "licence_url": TERMS,
        "changes": "Shortened: without pictures, sound, the word list and the presenter's lines.",
    }


def main() -> None:
    known = magazine.catalogue()
    for path in sorted(Path(sys.argv[1]).glob("*.html")):
        url, _, page = path.read_text(encoding="utf-8").partition("\n")
        try:
            found = article(url, page)
        except Exception as error:
            print(f"{url}: {error}", file=sys.stderr)
            continue
        if not found or magazine.refusal(found, known):
            continue
        print("\t".join((url, found["section"]["en"], found["level"], str(found["words"]), found["title"])))


if __name__ == "__main__":
    main()
