#!/usr/bin/env bash
# Read the topics one by one and confirm them: `just read [name]`.
# Shows a topic (ru, then en), asks y/n/s/q, marks both languages on y,
# writes remarks on n to target/review/notes.txt, and at the end commits
# content/reviews.lock and pushes it.
set -euo pipefail
trap 'stty sane 2>/dev/null || true' EXIT

by="${1:-Hara}"
out=target/review
remote=$(git remote -v | awk '/github\.com[:\/]shkrjnv\/refl/ {print $1; exit}')
branch=$(git branch --show-current)

# Fetch first, so the topics are the current ones and the push at the end
# doesn't collide with changes merged in the meantime.
sync() {
    [ -n "$remote" ] && [ -n "$branch" ] || return 0
    if ! git pull -q --rebase --autostash "$remote" "$branch"; then
        git rebase --abort 2>/dev/null || true
        echo "Не удалось подтянуть $remote/$branch (конфликт?). Пришли вывод git status." >&2
        return 1
    fi
}
sync || exit 1
build=(cargo run --locked --quiet -p content-build --)

"${build[@]}" report --review --out "$out" content >/dev/null

show() {
    if [ ! -t 1 ]; then
        cat "$1"
    elif command -v glow >/dev/null; then
        glow -p "$1"
    elif command -v nix >/dev/null; then
        nix run nixpkgs#glow -- -p "$1"
    else
        less -R "$1"
    fi
}

# Topics not yet confirmed in ru or en, foundations first: in the order of
# `report --missing` (importance × how many topics build on it).
mapfile -t open_topics < <(
    sed -n 's/^- \[ \] \[\([^]]*\)\].*/\1/p' "$out/topics/ru/README.md" "$out/topics/en/README.md" | sort -u
)
mapfile -t order < <("${build[@]}" report --missing content 2>/dev/null | sed -n 's/^\(en\.[^ ]*\) (priority.*/\1/p')
todo=()
for kc in "${order[@]}" "${open_topics[@]}"; do
    if printf '%s\n' "${open_topics[@]}" | grep -qxF -- "$kc" && ! printf '%s\n' "${todo[@]:-}" | grep -qxF -- "$kc"; then
        todo+=("$kc")
    fi
done
if [ "${#todo[@]}" -eq 0 ]; then
    echo "Все темы уже вычитаны."
    exit 0
fi

done_list=()
n=0
for kc in "${todo[@]}"; do
    n=$((n + 1))
    page="$out/read-$kc.md"
    {
        cat "$out/topics/ru/$kc.md"
        printf '\n\n---\n\n# English version\n\n'
        cat "$out/topics/en/$kc.md"
    } >"$page"
    show "$page"
    # glow can leave the terminal raw (Enter arrives as ^M): restore it.
    stty sane 2>/dev/null || true
    echo
    echo "[$n/${#todo[@]}] $kc"
    echo "  y — всё верно, отметить   n — есть ошибка   s — пропустить   q — закончить"
    read -r -p "> " answer
    case "$answer" in
        y | Y | д | Д)
            "${build[@]}" mark-reviewed --by "$by" --lang ru "topic:$kc" >/dev/null
            "${build[@]}" mark-reviewed --by "$by" --lang en "topic:$kc" >/dev/null
            done_list+=("$kc")
            echo "  отмечено"
            ;;
        n | N | н | Н)
            read -r -p "  Что не так (id задания и что поправить): " note
            printf '%s: %s\n' "$kc" "$note" >>"$out/notes.txt"
            echo "  записано в $out/notes.txt"
            ;;
        q | Q | й | Й)
            break
            ;;
        *)
            echo "  пропущено"
            ;;
    esac
done

if [ "${#done_list[@]}" -gt 0 ] && ! git diff --quiet -- content/reviews.lock; then
    git add content/reviews.lock
    git commit -q -m "review: ${done_list[*]}"
    if [ -n "$remote" ] && [ -n "$branch" ]; then
        sync || { echo "Отметки закоммичены локально; отправь позже: git pull --rebase && git push" >&2; exit 1; }
        git push -q "$remote" "$branch"
        echo "Отмечено и отправлено: ${#done_list[@]} тем(ы)."
    else
        echo "Отмечено и закоммичено: ${#done_list[@]} тем(ы). Не нашёл remote GitHub — сделай git push сам."
    fi
fi
if [ -s "$out/notes.txt" ]; then
    echo "Замечания: $out/notes.txt — пришли его содержимое."
fi
