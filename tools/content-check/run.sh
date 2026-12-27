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

# The plan's limit on use ended the last run. It is not a fault of the folder:
# wait and do the folder again.
limited() {
    [ -s log.txt ] && tail -n 1 log.txt | grep -q '"api_error":"usage_limit_reached"'
}

wait_for_limit() { # wait_for_limit <run>
    echo "$1: $(tail -n 1 log.txt | grep -oE "You've hit[^\"]*"); waiting, next try in ${CHECK_WAIT:-600} s" >&2
    sleep "${CHECK_WAIT:-600}"
}

ask() { # ask <text> [more flags]
    local text=$1
    shift
    claude -p "$text" --model "$model" --effort high --safe-mode \
        --tools Read,Grep,Write --allowedTools 'Edit(./*.md)' \
        --permission-mode dontAsk --add-dir "$root/refs" --output-format json \
        "$@" >>log.txt 2>&1
}

need() { # need <run> <file>
    if [ ! -s "$2" ]; then
        echo "$1: no $2, see target/check/$1/log.txt; run the same command again" >&2
        exit 1
    fi
}

check() { # check <run>; 2 when the limit stopped it
    local name=$1 session prompt ran
    if [ -s "$reports/$name.md" ]; then
        echo "$name: done before"
        return 0
    fi
    cd "$work/$name"
    rm -f answers.md report.md key.md log.txt
    session=$(cat /proc/sys/kernel/random/uuid)
    prompt="$(cat "$here/prompt.md")

The books are in $root/refs."
    [[ $name == w* ]] && prompt=$(cat "$here/prompt-words.md")

    ask "$prompt

Do step 1 now and stop." --session-id "$session" || true
    if limited; then return 2; fi
    need "$name" answers.md
    cp answers.md answers.first.md

    cp "$work/keys/$name.md" key.md
    ask "The key is here: key.md. Do step 2 now and save report.md." --resume "$session" || true
    if limited && [ ! -s report.md ]; then return 2; fi
    need "$name" report.md

    # The mark in the content names the model, so the report says which one ran.
    ran=$(grep -oE '"modelUsage":\{"[^"]+"' log.txt | cut -d'"' -f4 | sort -u | paste -sd' ' || true)
    {
        printf 'Checked by %s, %s\n\n' "${ran:-unknown model}" "$(date +%F)"
        cat report.md
        printf '\n## Answers before the key\n\n'
        cat answers.first.md
    } >"$reports/$name.md"
    echo "$name: $(grep -cE '\| *(BLOCK|ASK|FIX) *\|' report.md || true) finding(s)"
}

for name in "$@"; do
    while true; do
        code=0
        check "$name" || code=$?
        [ "$code" = 2 ] || break
        wait_for_limit "$name"
    done
    [ "$code" = 0 ] || exit "$code"
done
