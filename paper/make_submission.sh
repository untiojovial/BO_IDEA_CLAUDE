#!/bin/sh
# Builds submission/manuscript.pdf (anonymous) and submission/supplement.zip.
set -e
cd "$(dirname "$0")"
latexmk -C anonymous.tex >/dev/null 2>&1
latexmk -pdf -interaction=nonstopmode anonymous.tex >/dev/null 2>&1
mkdir -p submission
mv anonymous.pdf submission/manuscript.pdf
rm -f submission/supplement.zip
cd ..
git ls-files src experiments results tests lean pyproject.toml | zip -q -X paper/submission/supplement.zip -@
# Neither file may name the author or the repository.
tmp=$(mktemp -d)
unzip -q paper/submission/supplement.zip -d "$tmp"
pdftotext paper/submission/manuscript.pdf "$tmp/manuscript.txt"
pdfinfo paper/submission/manuscript.pdf > "$tmp/info.txt"
if grep -rniE "untiojovial|BO_IDEA|P.rez|Eduardo|Zaragoza|0009-0007|claude\.ai/code" "$tmp"; then echo "identifying text found"; exit 1; fi
rm -r "$tmp"
echo "ok"
