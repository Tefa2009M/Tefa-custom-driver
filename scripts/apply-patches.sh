#!/usr/bin/env bash
set -euo pipefail

MESA_DIR="$1"
PATCH_DIR="$2"
VARIANT="${3:-}"

apply_dir() {
  local dir="$1"
  local patches=()
  shopt -s nullglob
  patches=("$dir"/*.patch)
  shopt -u nullglob
  if [ "${#patches[@]}" -eq 0 ]; then
    echo "No patches in $dir"
    return 0
  fi
  for p in "${patches[@]}"; do
    echo "==> Checking $p"
    git -C "$MESA_DIR" apply --check "$p"
    echo "==> Applying $p"
    git -C "$MESA_DIR" apply "$p"
  done
}

apply_dir "$PATCH_DIR"

if [ -n "$VARIANT" ]; then
  if [ ! -d "$PATCH_DIR/$VARIANT" ]; then
    echo "ERROR: variant patch directory $PATCH_DIR/$VARIANT not found" >&2
    exit 1
  fi
  echo "==> Variant: $VARIANT"
  apply_dir "$PATCH_DIR/$VARIANT"
fi
