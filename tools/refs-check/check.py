#!/usr/bin/env python3
"""Find phrases of ours that repeat a reference book word for word.

Usage: check.py [<folder with the books as .txt>]   (default: refs)

Compares the grammar tasks, explanations, word cards and our own texts with
every book by runs of seven words (docs/18, «Проверка»). Short everyday
phrases that any book may contain are listed in `stock.txt`. Exits with 1 when
something else repeats. The books are not in the repository: put them into
`refs/`, which git ignores, and run `just refs-text` first.
"""
import json
import re
import sys
from pathlib import Path

RUN = 7
HERE = Path(__file__).resolve().parent
CONTENT = HERE.parent.parent / "content"
# Not ours: public-domain books and open articles keep their authors' words.
OUR_TEXTS = "original"


def words(text: str) -> list[str]:
    return re.findall(r"[a-z']+", text.lower().replace("’", "'"))


def runs(text: str):
    w = words(text)
    for i in range(len(w) - RUN + 1):
        yield " ".join(w[i : i + RUN])


def ours() -> dict[str, set[str]]:
    found: dict[str, set[str]] = {}

    def add(where: str, text: str) -> None:
        for run in runs(text):
            found.setdefault(run, set()).add(where)

    for path in sorted(CONTENT.glob("*/bank/source/*.json")):
        batch = json.loads(path.read_text(encoding="utf-8"))
        if not isinstance(batch, list):
            continue
        for topic in batch:
            for task in topic.get("tasks", []):
                text = task["stimulus"].replace("___", task["answer"])
                add(f"{topic['topic']}: {task['stimulus']}", re.sub(r"\([^)]*\)", "", text))
    records = [*CONTENT.glob("*/explanations*.ncl"), *CONTENT.glob("lexemes/*.ncl")]
    for path in sorted(records):
        for number, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
            add(f"{path.relative_to(CONTENT)}:{number}", line)
    for book in sorted(CONTENT.glob("books/*/book.ncl")):
        if f'"{OUR_TEXTS}"' not in book.read_text(encoding="utf-8"):
            continue
        for path in sorted(book.parent.rglob("*.txt")):
            add(str(path.relative_to(CONTENT)), path.read_text(encoding="utf-8"))
    return found


def main() -> int:
    refs = Path(sys.argv[1] if len(sys.argv) > 1 else "refs")
    books = sorted(refs.rglob("*.txt"))
    if not books:
        print(f"no .txt files in {refs}: put the books there and run `just refs-text`")
        return 2
    stock = {
        " ".join(words(line))
        for line in (HERE / "stock.txt").read_text(encoding="utf-8").splitlines()
        if line.strip() and not line.startswith("#")
    }
    mine = ours()
    repeats: dict[str, tuple[str, str]] = {}
    for book in books:
        for run in runs(book.read_text(encoding="utf-8", errors="ignore")):
            if run in mine and not any(run in s or s in run for s in stock):
                for where in mine[run]:
                    repeats.setdefault(where, (run, book.stem))
    for where, (run, book) in sorted(repeats.items()):
        print(f"{where}\n    «{run}» — {book}")
    print(f"{len(books)} books, {len(mine)} runs of {RUN} words, {len(repeats)} repeats")
    return 1 if repeats else 0


if __name__ == "__main__":
    sys.exit(main())
