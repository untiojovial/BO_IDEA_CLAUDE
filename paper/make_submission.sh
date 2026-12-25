#!/bin/sh
# Builds submission/manuscript.pdf (anonymous, in the journal's format) and submission/supplement.zip.
#   AI_MODEL='name and version' ./make_submission.sh /path/to/INFORMS-MOOR-Template
# The template must not be used to distribute papers, so manuscript.pdf is ignored by git.
set -e
[ -f "$1/informs4.cls" ] || { echo "usage: AI_MODEL='...' $0 TEMPLATE_DIR"; exit 2; }
[ -n "$AI_MODEL" ] || { echo "set AI_MODEL: the journal asks for the model that was used"; exit 2; }
template=$(cd "$1" && pwd)
cd "$(dirname "$0")"
tmp=$(mktemp -d)
mkdir -p submission "$tmp/check"
TEXINPUTS=".:$template:" latexmk -pdf -interaction=nonstopmode -outdir="$tmp" \
  -usepretex="$PRETEX\\def\\aitool{Claude Code (Anthropic; $AI_MODEL)}" informs.tex >/dev/null 2>&1
if grep -a "undefined\|ATTENTION: The" "$tmp/informs.log"; then echo "check the build"; exit 1; fi
cp "$tmp/informs.pdf" submission/manuscript.pdf
cd ..
git ls-files src experiments results tests lean pyproject.toml | zip -q -X "$tmp/supplement.zip" -@
cp paper/supplement_README.md "$tmp/README.md" && zip -q -X -j "$tmp/supplement.zip" "$tmp/README.md"
cp "$tmp/supplement.zip" paper/submission/supplement.zip
# Neither file may name the author or the repository.
unzip -q paper/submission/supplement.zip -d "$tmp/check"
pdftotext paper/submission/manuscript.pdf "$tmp/check/manuscript.txt"
pdfinfo paper/submission/manuscript.pdf > "$tmp/check/info.txt"
if grep -rniE "untiojovial|BO_IDEA|P.rez|Eduardo|Zaragoza|0009-0007|claude\.ai/code" "$tmp/check"; then echo "identifying text found"; exit 1; fi
echo "ok"
