#!/usr/bin/env python3
"""Files for checking tasks in a chat, one for each run (docs/19).

Usage: files.py <bundle.json> <folder>

Each file holds the prompt and up to three task groups that nobody has
reviewed. The options are shuffled and the key stands apart from the tasks, so
that the checker solves before it compares. `00.md` is the trial run.
"""
import json
import random
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
LANGS = ("en", "ru", "uz")
IN_ONE = 3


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
    for number, start in enumerate(range(0, len(groups), IN_ONE), 1):
        tasks, key = [], []
        for group, items in groups[start : start + IN_ONE]:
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
        save(folder / f"{number:02}.md", tasks, key)
    return number


def write_control(folder: Path) -> None:
    tasks, key = ["## control: mixed (English only)\n"], ["## control\n"]
    text = (HERE / "control.md").read_text(encoding="utf-8")
    for block in re.split(r"^#### ", text, flags=re.MULTILINE)[1:]:
        head = re.match(r"control\.(\d+) · (\w+)", block)
        field = dict(re.findall(r"^(?:- )?(Stimulus|Options|Answer|Why|Hint): (.*)$", block, re.MULTILINE))
        options = field["Options"].split(" · ") if "Options" in field else []
        tasks.append(task_lines(head[1], head[2], field["Stimulus"], options))
        key.append(f"{head[1]}. Key: {field['Answer']}\n  why en: {field['Why']}\n  hint en: {field['Hint']}")
    save(folder / "00.md", tasks + [""], key + [""])


def save(path: Path, tasks: list[str], key: list[str]) -> None:
    prompt = (HERE / "prompt.md").read_text(encoding="utf-8")
    parts = [prompt, "# Part 1. Tasks\n", *tasks, "# Part 2. Key\n", *key]
    path.write_text("\n".join(parts), encoding="utf-8")


def main() -> None:
    content = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))["content"]
    folder = Path(sys.argv[2])
    folder.mkdir(parents=True, exist_ok=True)
    for old in folder.glob("[0-9][0-9].md"):
        old.unlink()
    write_control(folder)
    print(f"{write_groups(content, folder)} files and the trial run 00.md in {folder}")


if __name__ == "__main__":
    main()
