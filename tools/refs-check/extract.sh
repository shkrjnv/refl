#!/usr/bin/env bash
# Text of the reference books: refs/*.pdf -> refs/*.txt (docs/18, «Проверка»).
# A scan has no text inside, so its pages are recognised, which takes minutes.
# A book that already has its .txt is skipped.
set -euo pipefail

refs="${1:-refs}"
shopt -s nullglob
books=("$refs"/*.pdf)
if [ ${#books[@]} -eq 0 ]; then
  echo "no PDF files in $refs"
  exit 1
fi

for pdf in "${books[@]}"; do
  txt="${pdf%.pdf}.txt"
  if [ -s "$txt" ]; then
    continue
  fi
  tmp="$(mktemp -d)"
  pdftotext -layout "$pdf" "$tmp/all.txt"
  pages="$(pdfinfo "$pdf" | awk '/^Pages:/ {print $2}')"
  # Under 200 characters a page means pictures of pages.
  if [ "$(wc -m < "$tmp/all.txt")" -lt $((pages * 200)) ]; then
    echo "scan, recognising $pages pages: $pdf"
    : > "$tmp/all.txt"
    for page in $(seq 1 "$pages"); do
      pdftoppm -r 200 -gray -png -f "$page" -l "$page" "$pdf" "$tmp/page"
      tesseract "$tmp"/page*.png - -l eng 2> /dev/null >> "$tmp/all.txt"
      rm "$tmp"/page*.png
    done
  fi
  mv "$tmp/all.txt" "$txt"
  rm -r "$tmp"
  echo "$txt"
done
