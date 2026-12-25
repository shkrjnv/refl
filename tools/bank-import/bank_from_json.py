#!/usr/bin/env python3
"""Turn generated bank JSON into content/a1-core/bank/<group>.ncl files.

Usage: bank_from_json.py <batch.json> [<content/a1-core/bank>]

The unit (`a1`, `a2`) is taken from the target folder, `content/<unit>-core/bank`.

The JSON is an array of topics (see the generation prompt): topic, group,
new_misconceptions[], tasks[]. Every task becomes a `bank_task` (live,
awaiting review in group `a1-<group>`); every new misconception gets its
record and micro-explanations (draft). An existing file is replaced.
"""
import json
import sys
from collections import defaultdict
from pathlib import Path

LANGS = ("en", "ru", "uz")


def s(text: str) -> str:
    """A Nickel string literal, trimmed."""
    text = text.strip().replace("\\", "\\\\").replace('"', '\\"').replace("%{", "%\\{")
    return f'"{text}"'


def loc(d: dict, indent: str) -> str:
    inner = ", ".join(f"{k} = {s(d[k])}" for k in LANGS)
    return "{ " + inner + " }"


def lst(items) -> str:
    return "[" + ", ".join(s(x) for x in items) + "]"


def wrong(entry: dict, key: str) -> str:
    fields = [f"{key} = {s(entry[key])}"]
    # A choice option without a misconception is noise (core: `None`).
    mis = entry.get("misconception")
    fields.append(f"misconception = {s(mis) if mis else 'null'}")
    if entry.get("confuses_with"):
        fields.append(f"confuses_with = {s(entry['confuses_with'])}")
    return "{ " + ", ".join(fields) + " }"


# The type in the id when a family has tasks of several types.
SUFFIX = {"choice": "choice", "find_error": "find", "gap_fill": "gap"}


def topic_file(t: dict, unit: str = "a1") -> str:
    group = t["group"]
    out = [
        f"# Bank: {t['topic']}. Generated draft text, imported by",
        "# tools/bank-import/bank_from_json.py; tasks are shown after review",
        f"# group `{unit}-{group}` is reviewed in ru and en.",
        'let b = import "../lib/build.ncl" in',
        "let micro = fun mis name lang_code text =>",
        "  {",
        f'    id = "expl.{unit}.mis.%{{name}}.short.%{{lang_code}}",',
        '    target = { kind = "misconception", id = mis },',
        '    depth = "short",',
        "    lang = lang_code,",
        "    body = text,",
        '    review = { status = "draft" },',
        "  }",
        "in",
        "{",
        "  misconceptions = [",
    ]
    for m in t.get("new_misconceptions", []):
        out += [
            "    {",
            f"      id = {s(m['id'])},",
            f"      title = {loc(m['title'], '')},",
            f"      affects = {lst(m['affects'])},",
            f"      origin = {s(m['origin'])},",
            f"      l1 = {{ uz = {str(m['l1']['uz']).lower()}, ru = {str(m['l1']['ru']).lower()} }},",
            f"      prior = {{ uz = {m['prior']['uz']}, ru = {m['prior']['ru']} }},",
            f"      remedy = {s(m.get('remedy', t['topic']))},",
            "    },",
        ]
    out += ["  ],", "  explanations = ["]
    for m in t.get("new_misconceptions", []):
        name = m["id"].removeprefix("en.mis.").replace(".", "-")
        for lang in LANGS:
            out.append(f"    micro {s(m['id'])} {s(name)} {s(lang)} {s(m['micro'][lang])},")
    out += ["  ],", "  items = ["]
    # A family has one instruction, so one task type: a family the JSON
    # uses for both types is split by type.
    kinds = defaultdict(set)
    for task in t["tasks"]:
        kinds[task["family"]].add(task["type"])
    counter = defaultdict(int)
    for task in t["tasks"]:
        family = task["family"]
        if len(kinds[family]) > 1:
            family = f"{family}.{SUFFIX[task['type']]}"
        counter[family] += 1
        fields = [
            f"group = {s(group)}",
            f"family = {s(family)}",
            f"n = {counter[family]}",
            f"kc = {s(t['topic'])}",
            f"difficulty = {task['difficulty']}",
            f"stimulus = {s(task['stimulus'])}",
            f"answer = {s(task['answer'])}",
        ]
        if task.get("version"):
            fields.append(f"version = {task['version']}")
        if task.get("instruction"):
            fields.append(f"instruction = {s(task['instruction'])}")
        if task.get("secondary"):
            fields.append(f"secondary = {lst(task['secondary'])}")
        if task["type"] in ("choice", "find_error"):
            opts = ", ".join(wrong(o, "text") for o in task["options"])
            fields.append(f"options = [{opts}]")
        else:
            accepted = task.get("accepted") or [task["answer"]]
            if task["answer"] not in accepted:
                accepted = [task["answer"]] + accepted
            fields.append(f"accepted = {lst(accepted)}")
            pats = ", ".join(wrong(w, "pattern") for w in task.get("expected_wrong", []))
            fields.append(f"expected_wrong = [{pats}]")
        fields.append(f"hint = {loc(task['hint'], '')}")
        fields.append(f"why = {loc(task['why'], '')}")
        body = ",\n      ".join(fields)
        out.append(f'    b.bank_task {s(task["type"])} {{\n      {body},\n    }},')
    out += ["  ],", "}", ""]
    return "\n".join(out)


def main() -> None:
    batch = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))
    bank = Path(sys.argv[2] if len(sys.argv) > 2 else "content/a1-core/bank")
    bank.mkdir(parents=True, exist_ok=True)
    unit = bank.resolve().parent.name.removesuffix("-core")
    for t in batch:
        path = bank / f"{t['group']}.ncl"
        path.write_text(topic_file(t, unit), encoding="utf-8")
        print(f"{path}: {len(t['tasks'])} tasks, {len(t.get('new_misconceptions', []))} new misconceptions")


if __name__ == "__main__":
    main()
