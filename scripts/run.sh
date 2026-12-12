#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_DIR="$ROOT_DIR/build"
OUTPUT_DIR="$ROOT_DIR/output"
command -v cobc >/dev/null 2>&1 || {
  echo "GnuCOBOL compiler 'cobc' was not found. Install GnuCOBOL 3.x." >&2
  exit 127
}
mkdir -p "$BUILD_DIR" "$OUTPUT_DIR"
cobc -x -free -Wall -o "$BUILD_DIR/banking" "$ROOT_DIR/src/BANKING.cob"
"$BUILD_DIR/banking" "$ROOT_DIR/data/accounts.csv" \
  "$ROOT_DIR/data/transactions.csv" "$OUTPUT_DIR"
echo "Reports written to $OUTPUT_DIR"
