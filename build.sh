#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
OUT_DIR="$ROOT/dist"
STAGE="$ROOT/.build/webos-app"
PACKAGE="$OUT_DIR/com.custom.quenq_1.0.0_all.ipk"
MAX_BYTES=$((2 * 1024 * 1024))

if ! command -v ares-package >/dev/null 2>&1; then
  echo "ares-package was not found. Install the LG webOS TV CLI first." >&2
  exit 1
fi

mkdir -p "$OUT_DIR"
mkdir -p "$STAGE"
cp "$ROOT/appinfo.json" "$ROOT/index.html" "$ROOT/app.js" "$ROOT/style.css" \
  "$ROOT/icon.png" "$ROOT/largeIcon.png" "$STAGE/"
rm -f "$PACKAGE"
ares-package --outdir "$OUT_DIR" "$STAGE"

if [ ! -f "$PACKAGE" ]; then
  echo "Expected package was not created: $PACKAGE" >&2
  exit 1
fi

SIZE=$(wc -c < "$PACKAGE" | tr -d ' ')
if [ "$SIZE" -ge "$MAX_BYTES" ]; then
  echo "Package is $SIZE bytes; expected less than 2 MiB." >&2
  exit 1
fi

echo "Built $PACKAGE ($SIZE bytes)."
