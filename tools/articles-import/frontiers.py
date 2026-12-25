#!/usr/bin/env python3
"""Import articles of Frontiers for Young Minds (CC BY 4.0) as library books.

Usage: frontiers.py <list.tsv> <content/books> [<cache dir>]

The list names a book, a DOI and the ru and uz titles of an article. For each
book the script writes `book.ncl` and one text file per article. The abstract,
figures, footnotes and references are left out, with the sentences that only
point to a figure; the other words are the authors'. Every chapter carries the
citation, the link and the licence, which CC BY asks for.
"""
import html
import re
import subprocess
import sys
import time
from html.parser import HTMLParser
from pathlib import Path

BOOKS = {
    "how-the-mind-works": ("How the Mind Works", "Как работает ум", "Aql qanday ishlaydi"),
    "living-world": ("The Living World", "Живой мир", "Jonli olam"),
    "from-earth-to-stars": ("From Earth to the Stars", "От Земли до звёзд", "Yerdan yulduzlargacha"),
    "our-planet": ("Our Planet", "Наша планета", "Sayyoramiz"),
    "choices-and-machines": ("Choices, Cities and Machines", "Выбор, города и машины", "Tanlov, shaharlar va mashinalar"),
}
LICENSE_URL = "https://creativecommons.org/licenses/by/4.0/"
CHANGES = "Shortened: without the abstract, figures and references."
AGENT = "Mozilla/5.0 (refl reading library import)"
# Sections after the text itself.
END = re.compile(
    r"^(glossary|conflict of interest|acknowledg|funding|references|article information|author|ai tool|"
    r"original source|supplementary|additional|data availability|ethics|related articles|footnote|abbreviations)",
    re.IGNORECASE,
)
FIGURE = r"(?:Figures?|Figs?\.|Tables?|Box|Boxes|Videos?|Supplementary)\s*\w*"


class Article(HTMLParser):
    """Headings and paragraphs of the full text, without figures and lists."""

    def __init__(self) -> None:
        super().__init__(convert_charrefs=True)
        self.blocks: list[tuple[str, str]] = []
        self.inside = False
        self.skipped: list[str] = []
        self.tag: str | None = None
        self.text = ""
        self.note = False

    def handle_starttag(self, tag, attrs):
        classes = dict(attrs).get("class") or ""
        if tag == "div" and "fulltext-content" in classes:
            self.inside = True
        if not self.inside:
            return
        if self.skipped:
            if tag == self.skipped[-1]:
                self.skipped.append(tag)
            return
        if tag in ("script", "style", "figure", "table", "aside", "ol", "ul") or (tag == "div" and "figure" in classes):
            self.skipped.append(tag)
        elif tag in ("h2", "h3", "p"):
            self.tag, self.text = tag, ""
        elif tag == "sup":
            self.note = True

    def handle_endtag(self, tag):
        if self.skipped:
            if tag == self.skipped[-1]:
                self.skipped.pop()
            return
        if tag == "sup":
            self.note = False
        elif tag == self.tag:
            text = " ".join(self.text.split())
            if text:
                self.blocks.append((tag, text))
            self.tag = None

    def handle_data(self, data):
        if self.tag and not self.skipped and not self.note:
            self.text += data


def clean(text: str) -> str:
    text = re.sub(r"\s*\[\d[\d,\s–-]*\]", "", text)
    text = re.sub(r"\s*\((?:see |adapted from )?" + FIGURE + r"[^)]*\)", "", text, flags=re.IGNORECASE)
    text = re.sub(r"\s+([.,;:?!])", r"\1", text)
    sentences = re.split(r"(?<=[.?!])\s+(?=[A-Z“\"])", text)
    return " ".join(s for s in sentences if not re.search(r"\b(?:Figure|Table|Box|Video) \d", s))


def fetch(doi: str, cache: Path) -> str:
    path = cache / (doi.split("/")[1] + ".html")
    if not path.exists() or path.stat().st_size < 20_000:
        url = f"https://kids.frontiersin.org/articles/{doi}"
        subprocess.run(["curl", "-fsSL", "-m", "60", "-A", AGENT, "-o", str(path), url], check=True)
        time.sleep(0.5)
    return path.read_text(encoding="utf-8")


def read(doi: str, cache: Path) -> dict:
    page = fetch(doi, cache)
    if "Creative Commons Attribution License (CC BY)" not in page:
        raise SystemExit(f"{doi}: the page does not name CC BY")
    parser = Article()
    parser.feed(page)
    blocks = []
    for tag, text in parser.blocks:
        if tag != "p" and END.match(text):
            break
        if tag == "p":
            text = clean(text)
        if text:
            blocks.append((tag, text))
    # A heading with nothing under it stood over a figure or a list.
    blocks = [b for i, b in enumerate(blocks) if b[0] == "p" or (i + 1 < len(blocks) and (blocks[i + 1][0] == "p" or b[0] == "h2"))]
    title = html.unescape(re.search(r"<title>(.*?)</title>", page, re.S)[1])
    title = re.split(r"\s+[·|]\s+", " ".join(title.split()))[0]
    cite = re.search(r"Citation</h3>(.*?)<h3", page, re.S)[1]
    cite = " ".join(html.unescape(re.sub(r"<[^>]+>", " ", cite)).split())
    if not blocks or doi not in cite:
        raise SystemExit(f"{doi}: the text or the citation was not found")
    return {"title": title, "cite": cite, "blocks": blocks}


def quoted(text: str) -> str:
    return '"' + text.replace("\\", "\\\\").replace('"', '\\"') + '"'


def main() -> None:
    listing, books = Path(sys.argv[1]), Path(sys.argv[2])
    cache = Path(sys.argv[3] if len(sys.argv) > 3 else "target/articles")
    cache.mkdir(parents=True, exist_ok=True)
    chosen: dict[str, list[tuple[str, str, str]]] = {}
    for line in listing.read_text(encoding="utf-8").splitlines():
        if line and not line.startswith("#"):
            book, doi, ru, uz = line.split("\t")
            chosen.setdefault(book, []).append((doi, ru, uz))
    for book, rows in chosen.items():
        folder = books / book
        folder.mkdir(parents=True, exist_ok=True)
        en, ru, uz = BOOKS[book]
        out = [
            "# Generated by tools/articles-import/frontiers.py; change frontiers.tsv, not this file.",
            "{",
            f"  id = {quoted('book.' + book)},",
            f"  title = {{ en = {quoted(en)}, ru = {quoted(ru)}, uz = {quoted(uz)} }},",
            '  level = "B2",',
            '  license = "cc-by-4.0",',
            '  source = "Frontiers for Young Minds",',
            "  chapters = [",
        ]
        words = 0
        for n, (doi, title_ru, title_uz) in enumerate(rows, 1):
            a = read(doi, cache)
            name = f"{n}-{doi.split('/')[1]}.txt"
            text = "\n\n".join(("## " + t) if tag != "p" else t for tag, t in a["blocks"])
            (folder / name).write_text(text + "\n", encoding="utf-8")
            words += len(text.split())
            out += [
                "    {",
                f"      title = {{ en = {quoted(a['title'])}, ru = {quoted(title_ru)}, uz = {quoted(title_uz)} }},",
                f"      file = {quoted(name)},",
                "      credit = {",
                f"        text = {quoted(a['cite'])},",
                f"        url = {quoted('https://doi.org/' + doi)},",
                '        license = "CC BY 4.0",',
                f"        license_url = {quoted(LICENSE_URL)},",
                f"        changes = {quoted(CHANGES)},",
                "      },",
                "    },",
            ]
        out += ["  ],", "}", ""]
        (folder / "book.ncl").write_text("\n".join(out), encoding="utf-8")
        print(f"{book}: {len(rows)} articles, {words} words")


if __name__ == "__main__":
    main()
