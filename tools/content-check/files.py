#!/usr/bin/env python3
"""Folders for checking tasks and word cards, one for each run (docs/19).

Usage: files.py <bundle.json> <folder with exported lexemes> <reviews.lock> <folder>

Every run gets `<folder>/<name>/tasks.md` and `<folder>/keys/<name>.md`. The key
lies outside the folder of the run: `run.sh` puts it there after the checker has
written its own answers. `t00` and `w00` are the trial runs.
"""
import json
import random
import re
import shutil
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
LANGS = ("en", "ru", "uz")
GROUPS_IN_ONE = 3
WORDS_IN_ONE = 100
LEVELS = ("A1", "A2", "B1", "B2", "C1")


def task_lines(name: str, kind: str, text: str, options: list[str], instruction: str = "") -> str:
    line = f"{name} ({kind.replace('_', ' ')}): {text}"
    if instruction:
        line += f"\n  {instruction}"
    if options:
        shuffled = sorted(options)
        random.Random(name).shuffle(shuffled)
        label = "Which part is wrong?" if kind == "find_error" else "Options:"
        line += f"\n  {label} " + " / ".join(shuffled)
    return line


def groups_of(content: dict) -> list[tuple[str, list[dict]]]:
    groups: dict[str, list[dict]] = {}
    for entry in content["items"]:
        item = entry["item"]
        if any(item["review"].get(lang, {}).get("status") != "reviewed" for lang in ("en", "ru")):
            groups.setdefault(item["review_group"], []).append(item)
    # The A1 topics are open already, so their tasks go first.
    return sorted(groups.items(), key=lambda g: (not g[0].startswith("a1"), g[0]))


def write_groups(content: dict, folder: Path) -> int:
    titles = {k["kc"]["id"]: k["kc"]["title"]["en"] for k in content["kcs"]}
    instructions = {i["id"]: i["text"]["en"] for i in content["instructions"]}
    mistakes = {m["id"]: m["title"]["en"] for m in content["misconceptions"]}
    groups = groups_of(content)
    number = 0
    for number, start in enumerate(range(0, len(groups), GROUPS_IN_ONE), 1):
        tasks, key = [], []
        for group, items in groups[start : start + GROUPS_IN_ONE]:
            topic = titles[items[0]["slots"][0]["kcs"][0]["kc"]]
            tasks.append(f"## {group}: {topic} ({len(items)} tasks)\n")
            key.append(f"## {group}\n")
            hints: dict[str, dict] = {}
            for n, item in enumerate(items, 1):
                slot = item["slots"][0]
                named = lambda c: f" [{mistakes[c]}]" if c else ""
                options = [slot["answer"]] + [o["text"] for o in slot["options"]] if slot["options"] else []
                # Choices need no instruction; what to write in a gap does.
                instruction = "" if options else instructions[item["instruction"]]
                tasks.append(task_lines(str(n), item["type"], item["stimulus"]["text"], options, instruction))
                # In "find the mistake" the other parts are right English.
                wrong = [
                    o["text"] + named(o.get("misconception"))
                    for o in slot["options"]
                    if item["type"] != "find_error"
                ]
                wrong += [w["pattern"] + named(w.get("misconception")) for w in slot["expected_wrong"]]
                family = item["family"].split(".")[-2]
                hints[family] = slot["hint"]
                key.append(
                    f"{n} ({family}). Key: {slot['answer']}. Accepted: {' / '.join(slot['accepted'])}. "
                    + (f"Wrong: {'; '.join(wrong)}" if wrong else "") + "\n" + "\n".join(f"  why {l}: {slot['why'][l]}" for l in LANGS)
                )
            tasks.append("")
            key.append("\nHints, one for each kind of task in brackets above:")
            key += [f"  {family} {l}: {hint[l]}" for family, hint in hints.items() for l in LANGS]
            key.append("")
        save(folder, f"t{number:02}", tasks, key)
    return number


def write_task_trial(folder: Path) -> None:
    tasks, key = ["## control: mixed (English only)\n"], ["## control\n"]
    text = (HERE / "control.md").read_text(encoding="utf-8")
    for block in re.split(r"^#### ", text, flags=re.MULTILINE)[1:]:
        head = re.match(r"control\.(\d+) · (\w+)", block)
        field = dict(re.findall(r"^(?:- )?(Stimulus|Options|Answer|Why|Hint): (.*)$", block, re.MULTILINE))
        options = field["Options"].split(" · ") if "Options" in field else []
        tasks.append(task_lines(head[1], head[2], field["Stimulus"], options))
        key.append(f"{head[1]}. Key: {field['Answer']}\n  why en: {field['Why']}\n  hint en: {field['Hint']}")
    save(folder, "t00", tasks, key)


def card(n: int, w: dict) -> tuple[str, str]:
    """The card with a gap for the word, and the whole card."""
    forms = sorted([w["lemma"], *w["forms"]], key=len, reverse=True)
    word = re.compile(r"(?<![A-Za-z])(" + "|".join(map(re.escape, forms)) + r")(?![A-Za-z])", re.IGNORECASE)
    examples = " ".join(w["examples"])
    return (
        f"{n}. ({w['pos']}) {w['en']}\n  {word.sub('___', examples)}",
        f"{n}. {w['lemma']} ({w['pos']}, {w['level']}): {w['en']}\n  ru: {w['ru']}\n  uz: {w['uz']}\n"
        f"  {examples}\n  with: {'; '.join(w['with'])}",
    )


def save_words(folder: Path, name: str, title: str, words: list[dict]) -> None:
    cards = [card(n, w) for n, w in enumerate(words, 1)]
    head = f"## {title} ({len(words)} cards)\n"
    save(folder, name, [head, *(c[0] for c in cards)], [head, *(c[1] for c in cards)])


def write_words(lexemes: list[dict], reviewed: set[str], folder: Path) -> int:
    words = [
        dict(
            lemma=x["lemma"], pos=x["pos"], level=x["level"], forms=x["forms"], rank=x["frequency_rank"],
            en=s["definition_en"], ru=s["gloss_ru"], uz=s["gloss_uz"],
            examples=[e["text"] for e in s["examples"]], **{"with": s["collocations"]},
        )
        for x in lexemes
        for s in x["senses"]
        if s["id"] not in reviewed
    ]
    words.sort(key=lambda w: (LEVELS.index(w["level"]), w["rank"], w["lemma"]))
    starts = range(0, len(words), WORDS_IN_ONE)
    for number, start in enumerate(starts, 1):
        name = f"w{number:02}"
        save_words(folder, name, f"words {number}", words[start : start + WORDS_IN_ONE])
    return len(starts)


def write_word_trial(folder: Path) -> None:
    words = []
    for line in (HERE / "control-words.tsv").read_text(encoding="utf-8").splitlines():
        if line.startswith("#"):
            continue
        lemma, pos, en, ru, uz, example, collocations = line.split("\t")
        words.append(
            dict(lemma=lemma, pos=pos, level="A1–B1", forms=[], en=en, ru=ru, examples=[example],
                 uz=uz.replace("'", "\u02bb"), **{"with": collocations.split("; ")})
        )
    save_words(folder, "w00", "words 0", words)


def save(folder: Path, name: str, tasks: list[str], key: list[str]) -> None:
    run = folder / name
    run.mkdir()
    (run / "tasks.md").write_text("\n".join(tasks) + "\n", encoding="utf-8")
    (folder / "keys" / f"{name}.md").write_text("\n".join(key) + "\n", encoding="utf-8")


def main() -> None:
    bundle, lexemes, lock, out = sys.argv[1:5]
    content = json.loads(Path(bundle).read_text(encoding="utf-8"))["content"]
    words = [
        word
        for file in sorted(Path(lexemes).glob("*.json"))
        for word in json.loads(file.read_text(encoding="utf-8"))["lexemes"]
    ]
    folder = Path(out)
    shutil.rmtree(folder, ignore_errors=True)
    (folder / "keys").mkdir(parents=True)
    # A sense counts as reviewed when English and Russian are; Uzbek follows them.
    langs: dict[str, set[str]] = {}
    for line in Path(lock).read_text(encoding="utf-8").splitlines():
        entry = json.loads(line)
        if entry["record"].startswith("sense:"):
            langs.setdefault(entry["record"].removeprefix("sense:"), set()).add(entry["lang"])
    reviewed = {sense for sense, done in langs.items() if {"en", "ru"} <= done}
    write_task_trial(folder)
    write_word_trial(folder)
    tasks, cards = write_groups(content, folder), write_words(words, reviewed, folder)
    print(f"{folder}: trial runs t00 and w00, tasks t01–t{tasks:02}, words w01–w{cards:02}")


if __name__ == "__main__":
    main()
