#!/usr/bin/env bash
# Sync (or verify parity of) the WIT ABI, shared MoonBit helpers, and component
# build pipeline from a local checkout of getvelvet/velvet.
#
# Usage:
#   ./scripts/sync-velvet-abi.sh /path/to/velvet
#   ./scripts/sync-velvet-abi.sh --check /path/to/velvet
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MODE="sync"
if [[ "${1:-}" == "--check" ]]; then
  MODE="check"
  shift
fi

VELVET_DIR="${1:-}"
if [[ -z "$VELVET_DIR" ]]; then
  echo "Usage: $0 [--check] /path/to/velvet" >&2
  exit 2
fi

VELVET_DIR="$(cd "$VELVET_DIR" && pwd)"
for req in "$VELVET_DIR/wit/velvet-provider.wit" "$VELVET_DIR/wit/velvet-provider-v2.wit" \
           "$VELVET_DIR/plugins/build-component.sh" "$VELVET_DIR/plugins/common/moon.pkg"; do
  [[ -f "$req" ]] || { echo "error: missing $req — pass the root of a getvelvet/velvet checkout" >&2; exit 1; }
done

if [[ "$MODE" == "check" ]]; then
  diff -u "$VELVET_DIR/plugins/build-component.sh" "$ROOT/build-component.sh"
  for wit in "$VELVET_DIR"/wit/*.wit; do
    diff -u "$wit" "$ROOT/wit/$(basename "$wit")"
  done
  diff -ru "$VELVET_DIR/plugins/common" "$ROOT/common"
  echo "OK: wit/, common/, and build-component.sh match $VELVET_DIR"
  exit 0
fi

cp "$VELVET_DIR/plugins/build-component.sh" "$ROOT/build-component.sh"
rm -f "$ROOT"/wit/*.wit
cp "$VELVET_DIR"/wit/*.wit "$ROOT/wit/"
rm -rf "$ROOT/common"
cp -R "$VELVET_DIR/plugins/common" "$ROOT/common"

echo "Synced wit/, common/, and build-component.sh from $VELVET_DIR"
echo "Run ./build.sh && ./package.sh to verify the updated ABI."
