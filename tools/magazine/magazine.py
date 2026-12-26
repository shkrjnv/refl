#!/usr/bin/env python3
"""Make today's issue of the magazine from openly licensed articles.

Usage: magazine.py <published folder> [--date YYYY-MM-DD] [--bundle <bundle.json>]
                   [--sources <sources.json>] [--book-build <binary>]

The folder is a checkout of the branch `magazine`: `index.json` and one compiled
book per issue. A run picks up to four articles (see `choose`),
checks length, difficulty and subject, compiles them with `book-build` like any
other book and updates the index. A day without suitable articles fails, so that the owner hears of it.
Nobody reads the articles before a learner does, so the checks are strict and
the app says that the text is not reviewed (docs/16, «Журнал»).
"""
import argparse
import datetime
import importlib.util
import json
import re
import subprocess
import sys
import tempfile
import urllib.request
import xml.etree.ElementTree as ET
from html.parser import HTMLParser
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
AGENT = "refl-magazine/1.0 (+https://github.com/shkrjnv/refl)"
ARTICLES = 4  # in one issue
KEPT = 60  # issues on the shelf
WORDS = (250, 1800)
MAX_AGE = 120  # days since an article came out
# Share of words outside the A1–B2 catalogue: up to the first number the text
# is B2, up to the second C1, above it is too hard for the magazine.
HARD = (0.07, 0.12)
# Longer sentences than this on average make a text C1 even with easy words.
LONG = 22
# Fewer hard words and shorter sentences than this: B1.
EASY = (0.04, 16)
CONTENT = "{http://purl.org/rss/1.0/modules/content/}encoded"
CREATOR = "{http://purl.org/dc/elements/1.1/}creator"
# Learners start at eight: one word of the first list is enough to leave an
# article out; of the second there may be two different words, five in all.
NEVER = re.compile(
    r"\b(rap(?:e[ds]?|ists?)|sex(?:ual\w*|ist|ism|y)?|porn\w*|suicid\w*|genocid\w*|tortur\w*|massacr\w*|terroris\w*|"
    r"behead\w*|incest|prostitut\w*|paedophil\w*|pedophil\w*|femicid\w*|cocaine|heroin|cannabis|marijuana|overdos\w*|"
    r"lynch\w*|slaughter\w*|holocaust|nazis?|jihad\w*|abortion\w*|genital\w*|nud(?:e|ity)|erotic\w*|gambl\w*|casinos?)\b",
    re.IGNORECASE,
)
RARELY = re.compile(
    r"\b(beers?|wines?|vodka|whisk(?:e)?y|nightclubs?|cabarets?|pubs?|wars?|kill\w*|murder\w*|violen\w*|weapons?|bomb\w*|attack\w*|protest\w*|elections?|regimes?|dictator\w*|"
    r"occupation|sanctions|drugs?|alcohol|assault\w*|abus\w*|victims?|corps?es?|shot|shooting|guns?|militar\w*|soldiers?|"
    r"president|ministers?|governments?|parliament|propaganda|refugees?|arrest\w*|prison\w*|jail\w*)\b",
    re.IGNORECASE,
)
MONTHS_RU = "января февраля марта апреля мая июня июля августа сентября октября ноября декабря".split()
MONTHS_UZ = "yanvar fevral mart aprel may iyun iyul avgust sentabr oktabr noyabr dekabr".split()


def frontiers_module():
    path = ROOT / "tools/articles-import/frontiers.py"
    spec = importlib.util.spec_from_file_location("frontiers", path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def fetch(url: str) -> bytes:
    request = urllib.request.Request(url, headers={"User-Agent": AGENT})
    with urllib.request.urlopen(request, timeout=60) as response:
        return response.read()


class Blocks(HTMLParser):
    """Paragraphs and subheadings of a feed's article, without captions.

    Any text outside the skipped parts is kept, whatever tag holds it: the
    questions of an interview often stand in a bare `div`, and losing them
    would leave answers to nothing.
    """

    VOID = {"br", "img", "hr", "input", "wbr", "source", "embed", "col", "area", "track", "link", "meta"}
    SKIPPED = {"figure", "figcaption", "table", "script", "style", "iframe", "aside", "form", "sup"}

    BLOCKS = {"p", "h2", "h3", "h4", "h5", "blockquote", "div", "section", "article", "li", "ul", "ol"}

    def __init__(self, drop: set[str]) -> None:
        super().__init__(convert_charrefs=True)
        self.drop, self.depth = drop, 0
        self.blocks: list[tuple[str, str]] = []
        self.tag, self.text = "p", ""

    def handle_starttag(self, tag, attrs):
        if tag in self.VOID:
            if tag == "br":
                self.text += " "
            return
        classes = set((dict(attrs).get("class") or "").split())
        if self.depth or tag in self.SKIPPED or classes & self.drop:
            self.depth += 1
        elif tag in self.BLOCKS:
            self.close()
            self.tag = "h2" if tag[0] == "h" else "p"

    def handle_endtag(self, tag):
        if tag in self.VOID:
            return
        if self.depth:
            self.depth -= 1
        elif tag in self.BLOCKS:
            self.close()

    def handle_data(self, data):
        if not self.depth:
            self.text += data

    def close(self):
        # A quotation mark after a space would become a sentence of its own.
        text = re.sub(r"([.!?,]) ([”\"])(?=\s|$)", r"\1\2", " ".join(self.text.split()))
        if text:
            self.blocks.append((self.tag, text))
        self.tag, self.text = "p", ""


def without_loose_headings(blocks):
    return [
        b for i, b in enumerate(blocks) if b[0] == "p" or (i + 1 < len(blocks) and blocks[i + 1][0] == "p")
    ]


def from_feed(source: dict, section: dict, seen: set[str], today: datetime.date):
    root = ET.fromstring(fetch(section["feed"]))
    drop_text = re.compile(source["drop_text"], re.IGNORECASE)
    for item in root.iter("item"):
        link = (item.findtext("link") or "").strip()
        body = item.findtext(CONTENT) or ""
        title = " ".join((item.findtext("title") or "").split())
        if not link.startswith(source["site"]) or link in seen or not body or not title:
            continue
        date = datetime.datetime.strptime(item.findtext("pubDate").strip()[5:16], "%d %b %Y").date()
        if (today - date).days > MAX_AGE:
            continue
        categories = {c.text for c in item.iter("category")}
        if categories & set(source["skip_categories"]):
            continue
        parser = Blocks(set(source["drop_classes"]))
        parser.feed(body)
        parser.close()
        # Without the footer the feed has changed its shape: do not guess.
        if "gv-rss-footer" not in body:
            raise ValueError(f"{link}: the article has no footer, the feed has changed")
        authors = author(body) or (item.findtext(CREATOR) or "").strip()
        blocks = without_loose_headings([b for b in parser.blocks if not drop_text.search(b[1])])
        yield {
            "title": title,
            "url": link,
            "section": section["section"],
            "blocks": blocks,
            "credit": f"{authors} ({date.year}). {title}. {source['name']}, {date.day} {date:%B %Y}.",
            "licence": source["licence"],
            "licence_url": source["licence_url"],
            "changes": "Shortened: without pictures, captions and notes of the editors.",
        }


def author(body: str) -> str | None:
    """The name after "Written by" in the footer: a guest author is only there."""
    footer = body[body.index("gv-rss-footer"):] if "gv-rss-footer" in body else ""
    found = re.search(r"Written (?:.*?)by\s*(.+?)(?:</span>|</p>|</div>|<br|$)", footer, re.S | re.I)
    if not found:
        return None
    names = " ".join(re.sub(r"<[^>]+>", " ", found[1]).split())
    return names if 2 < len(names) < 120 else None


def from_frontiers(source: dict, seen: set[str], cache: Path):
    module = frontiers_module()
    page = fetch(source["list"]).decode("utf-8")
    known = (ROOT / "tools/articles-import/frontiers.tsv").read_text(encoding="utf-8")
    for doi in dict.fromkeys(re.findall(r'href="/articles/(10\.3389/frym\.[\d.]+\d)"', page)):
        url = f"https://doi.org/{doi}"
        if url in seen or doi in known:
            continue
        article = module.read(doi, cache)
        yield {
            "title": article["title"],
            "url": url,
            "section": source["section"],
            "blocks": article["blocks"],
            "credit": article["cite"],
            "licence": "CC BY 4.0",
            "licence_url": module.LICENSE_URL,
            "changes": module.CHANGES,
        }


def from_voa(rows: list[list[str]], seen: set[str], other_than: str | None):
    """The next articles of the list `voa.tsv`; see voa.py about the source."""
    import voa

    for url, section, *_ in rows:
        if url in seen or section == other_than:
            continue
        article = voa.article(url, fetch(url).decode("utf-8"))
        if article is None:
            print(f"  left out: {url} (the page has changed)")
            continue
        yield article


def voa_rows() -> list[list[str]]:
    lines = Path(__file__).with_name("voa.tsv").read_text(encoding="utf-8").splitlines()
    return [line.split("\t") for line in lines if line and not line.startswith("#")]


def catalogue() -> set[str]:
    known = set()
    for line in (ROOT / "data/words.tsv").read_text(encoding="utf-8").splitlines():
        if line and not line.startswith("#"):
            row = line.split("\t")
            known.add(row[0].lower())
            known.update(re.findall(r"[a-z']+", row[5].lower()) if len(row) > 5 else [])
    return known


def base_forms(word: str):
    yield word
    for ending, others in (("ies", ["y"]), ("ied", ["y"]), ("es", ["", "e"]), ("s", [""]), ("ed", ["", "e"]),
                           ("ing", ["", "e"]), ("er", ["", "e"]), ("est", ["", "e"]), ("ly", ["", "le"]), ("n't", [""]), ("'s", [""])):
        if word.endswith(ending) and len(word) > len(ending) + 1:
            stem = word[: -len(ending)]
            yield from (stem + other for other in others)
            if len(stem) > 2 and stem[-1] == stem[-2]:
                yield stem[:-1]


def hard_share(text: str, known: set[str]) -> float:
    """Words outside the catalogue; names (capital letter, not first) are not counted."""
    total = hard = 0
    for sentence in re.split(r"(?<=[.!?])\s+", text.replace("’", "'")):
        for i, word in enumerate(re.findall(r"[A-Za-z][A-Za-z']*", sentence)):
            if i and word[0].isupper():
                continue
            total += 1
            hard += not any(form in known for form in base_forms(word.lower().strip("'")))
    return hard / max(total, 1)


def refusal(article: dict, known: set[str]) -> str | None:
    """Why an article is left out, or None."""
    text = "\n".join(t for _, t in article["blocks"])
    count = len(text.split())
    if not WORDS[0] <= count <= WORDS[1]:
        return f"{count} words"
    whole = article["title"] + "\n" + text
    if found := NEVER.search(whole):
        return f"the word «{found[0]}»"
    found = [w.lower().removesuffix("s") for w in RARELY.findall(whole)]
    if len(found) > 5 or len(set(found)) > 2:
        return "subject: " + ", ".join(sorted(set(found)))
    if RARELY.search(article["title"]):
        return "subject of the title"
    letters = re.findall(r"[^\W\d_]", text)
    if sum(c.isascii() for c in letters) < 0.97 * len(letters):
        return "not only English"
    share = hard_share(text, known)
    if share > HARD[1]:
        return f"too hard: {share:.0%} of the words are above B2"
    sentences = len(re.findall(r"[.!?][”\"’)]*(?:\s|$)", text))
    length = count / max(sentences, 1)
    if share <= EASY[0] and length <= EASY[1]:
        article["level"] = "B1"
    else:
        article["level"] = "B2" if share <= HARD[0] and length <= LONG else "C1"
    article["words"] = count
    return None


def choose(sources: dict, seen: set[str], known: set[str], today: datetime.date, cache: Path) -> list[dict]:
    """Two easy articles from the archive of VOA on different subjects, one by
    scientists and one from the feeds, whose sections take turns. What a source
    can't give, VOA gives."""
    makers = [
        (f"{feed['name']}, {section['section']['en']}", lambda f=feed, s=section: from_feed(f, s, seen, today))
        for feed in sources["feeds"]
        for section in feed["sections"]
    ]
    start = today.toordinal() % max(len(makers), 1)
    feeds = makers[start:] + makers[:start]
    rows = voa_rows()
    last: list[str | None] = [None]
    archive = ("VOA Learning English", lambda: from_voa(rows, seen, last[0]))
    science = (sources["frontiers"]["name"], lambda: from_frontiers(sources["frontiers"], seen, cache))
    makers = [archive, archive, science, *feeds, archive, archive]
    chosen: list[dict] = []
    failed = 0
    for name, make in makers:
        if len(chosen) == ARTICLES:
            break
        if (name, make) in feeds and any(a["source"] not in ("VOA Learning English", sources["frontiers"]["name"]) for a in chosen):
            continue
        try:
            for article in make():
                why = refusal(article, known)
                if why:
                    print(f"  left out: {article['title']} ({why})")
                    continue
                print(f"{name}: {article['title']}, {article['words']} words, {article['level']}")
                article["source"] = name.split(",")[0]
                last[0] = article["section"]["en"]
                chosen.append(article)
                # The same article may stand in two sections.
                seen.add(article["url"])
                break
        except Exception as error:  # one broken source must not stop the issue
            failed += 1
            print(f"::warning::{name}: {error}")
    if failed == len(makers):
        raise SystemExit("no source could be read")
    return chosen


def quoted(text: str) -> str:
    return '"' + text.replace("\\", "\\\\").replace('"', '\\"').replace("%{", "%\\{") + '"'


def manifest(issue: str, today: datetime.date, articles: list[dict], folder: Path) -> None:
    folder.mkdir(parents=True)
    title = {
        "en": f"Magazine, {today.day} {today:%B %Y}",
        "ru": f"Журнал, {today.day} {MONTHS_RU[today.month - 1]} {today.year}",
        "uz": f"Jurnal, {today.year}-yil {today.day}-{MONTHS_UZ[today.month - 1]}",
    }
    names = lambda t: "{ " + ", ".join(f"{l} = {quoted(t[l])}" for l in ("en", "ru", "uz")) + " }"
    # The middle one: an issue has texts of different difficulty.
    level = sorted(a["level"] for a in articles)[(len(articles) - 1) // 2]
    out = ["{", f"  id = {quoted(issue)},", f"  title = {names(title)},", f'  level = "{level}",', '  license = "cc-by",',
           f"  source = {quoted(', '.join(dict.fromkeys(a['source'] for a in articles)))},", "  chapters = ["]
    for n, a in enumerate(articles, 1):
        text = "\n\n".join(("## " + t) if tag != "p" else t for tag, t in a["blocks"])
        (folder / f"{n}.txt").write_text(text + "\n", encoding="utf-8")
        out += ["    {", f"      title = {names(dict.fromkeys(('en', 'ru', 'uz'), a['title']))},", f'      file = "{n}.txt",',
                "      credit = {", f"        text = {quoted(a['credit'])},", f"        url = {quoted(a['url'])},",
                f"        license = {quoted(a['licence'])},", f"        license_url = {quoted(a['licence_url'])},",
                f"        changes = {quoted(a['changes'])},", "      },", "    },"]
    (folder / "book.ncl").write_text("\n".join(out + ["  ],", "}", ""]), encoding="utf-8")


def compiled(issue: str, today: datetime.date, articles: list[dict], book_build: str, bundle: Path) -> bytes:
    with tempfile.TemporaryDirectory() as tmp:
        work = Path(tmp)
        manifest(issue, today, articles, work / "books/issue")
        subprocess.run([book_build, str(work / "books"), "--out", str(work / "out"), "--bundle", str(bundle),
                        "--third-party", str(ROOT / "THIRD_PARTY.md"), "--content-license", str(ROOT / "content/LICENSE"),
                        "--lock", str(work / "versions.lock"), "--relock"], check=True, stdout=subprocess.DEVNULL)
        return (work / "out" / f"{issue}.json").read_bytes()


def main() -> None:
    args = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    args.add_argument("published", type=Path)
    args.add_argument("--date", type=datetime.date.fromisoformat, default=datetime.datetime.now(datetime.UTC).date())
    args.add_argument("--bundle", type=Path, default=ROOT / "target/bundle.json")
    args.add_argument("--sources", type=Path, default=Path(__file__).with_name("sources.json"))
    args.add_argument("--book-build", default="book-build")
    args = args.parse_args()

    args.published.mkdir(parents=True, exist_ok=True)
    index_path = args.published / "index.json"
    index = json.loads(index_path.read_text(encoding="utf-8")) if index_path.exists() else {"issues": [], "seen": []}
    issue = f"book.magazine-{args.date}"
    if any(entry["id"] == issue for entry in index["issues"]):
        print(f"{issue} is already out")
        return
    sources = json.loads(args.sources.read_text(encoding="utf-8"))
    with tempfile.TemporaryDirectory() as cache:
        chosen = choose(sources, set(index["seen"]), catalogue(), args.date, Path(cache))
    # Each article alone first: one that the reader can't show must not take the
    # others with it, nor come back tomorrow.
    articles, broken = [], []
    for article in chosen:
        try:
            compiled(issue, args.date, [article], args.book_build, args.bundle)
            articles.append(article)
        except subprocess.CalledProcessError:
            print(f"::warning::does not compile: {article['url']}")
            broken.append(article["url"])
    if not articles:
        raise SystemExit("nothing for today: see the reasons above")
    data = compiled(issue, args.date, articles, args.book_build, args.bundle)
    book = json.loads(data)
    name = f"{issue}.{book['version'][:12]}.json"
    (args.published / name).write_bytes(data)
    index["issues"].insert(0, {
        "id": issue, "date": str(args.date), "file": name, "version": book["version"], "bytes": len(data),
        "level": book["level"], "title": book["title"],
        "articles": [{k: a[k] for k in ("title", "section", "source", "level", "words")} for a in articles],
    })
    for old in index["issues"][KEPT:]:
        (args.published / old["file"]).unlink(missing_ok=True)
    index["issues"] = index["issues"][:KEPT]
    index["seen"] = [a["url"] for a in articles] + broken + index["seen"]
    index_path.write_text(json.dumps(index, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    print(f"{name}: {len(articles)} articles")


if __name__ == "__main__":
    main()
