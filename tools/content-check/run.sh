#!/usr/bin/env bash
# Checks the folders made by files.py with Claude Code, one session a folder
# (docs/19). Usage: run.sh <name>...   for example: run.sh t00 w00
#
# The checker reads its own folder and the books, nothing else: other reads would
# ask for permission, and dontAsk refuses. It gets the key only after it has saved its answers. A folder that has a report in
# review/sonnet/ is skipped, so after a stop the same command goes on.
set -euo pipefail

root=$(cd "$(dirname "$0")/../.." && pwd)
here=$root/tools/content-check
work=$root/target/check
reports=$root/review/sonnet
model=${CHECK_MODEL:-claude-sonnet-5-6}
mkdir -p "$reports"

if [ ! -d "$root/refs" ]; then
    echo "refs/ with the books is missing (docs/18)" >&2
    exit 1
fi

ask() { # ask <text> [more flags]
    local text=$1
    shift
    claude -p "$text" --model "$model" --effort high --safe-mode \
        --tools Read,Grep,Write --allowedTools 'Edit(./*.md)' \
        --permission-mode dontAsk --add-dir "$root/refs" "$@" >>log.txt 2>&1
}

need() { # need <run> <file>
    if [ ! -s "$2" ]; then
        echo "$1: no $2, see target/check/$1/log.txt; run the same command again" >&2
        exit 1
    fi
}

for name in "$@"; do
    if [ -s "$reports/$name.md" ]; then
        echo "$name: done before"
        continue
    fi
    cd "$work/$name"
    rm -f answers.md report.md key.md
    session=$(cat /proc/sys/kernel/random/uuid)
    prompt=$here/prompt.md
    [[ $name == w* ]] && prompt=$here/prompt-words.md

    ask "$(cat "$prompt")

The books are in $root/refs. Do step 1 now and stop." --session-id "$session" || true
    need "$name" answers.md
    cp answers.md answers.first.md

    cp "$work/keys/$name.md" key.md
    ask "The key is here: key.md. Do step 2 now and save report.md." --resume "$session" || true
    need "$name" report.md

    {
        cat report.md
        printf '\n## Answers before the key\n\n'
        cat answers.first.md
    } >"$reports/$name.md"
    echo "$name: $(grep -cE '\| *(BLOCK|ASK|FIX) *\|' report.md || true) finding(s)"
done
