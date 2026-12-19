#!/bin/sh
set -e
HERE=$(dirname "$0")

OUT="${1:-$HERE/Lakshit_Verma_CV.pdf}"
FONT_PATH="${FONT_PATH:-$HERE/../fonts-cm}"
typst compile --ignore-system-fonts --font-path "$FONT_PATH" "$HERE/Lakshit_Verma_CV.typ" "$OUT"
