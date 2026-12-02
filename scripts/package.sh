#!/usr/bin/env bash
set -euo pipefail

MESA_DIR="$1"
META_SRC="$2"
OUT_DIR="$3"
SHA="$4"
NDK_ROOT="${5:?NDK_ROOT (5th argument) is required}"
DRIVER_NAME="${6:-}"
ZIP_BASE="${7:-turnip-a722}"
REPO_SLUG="Tefa2009M/Tefa-custom-driver"

NDK_BIN="$NDK_ROOT/toolchains/llvm/prebuilt/linux-x86_64/bin"
STRIP_BIN="$NDK_BIN/llvm-strip"
READELF="$NDK_BIN/llvm-readelf"
[ -x "$STRIP_BIN" ] || { echo "ERROR: llvm-strip not found at $STRIP_BIN" >&2; exit 1; }
[ -x "$READELF" ] || { echo "ERROR: llvm-readelf not found at $READELF" >&2; exit 1; }

LIB_SRC="$(find "$MESA_DIR/build-android" -type f -name 'libvulkan_freedreno.so' -print -quit)"
if [ -z "$LIB_SRC" ]; then
  echo "ERROR: libvulkan_freedreno.so not found under $MESA_DIR/build-android. Candidate .so files:" >&2
  find "$MESA_DIR/build-android" -type f -name '*.so' -print >&2
  exit 1
fi
LIBNAME="$(basename "$LIB_SRC")"
echo "==> Library: $LIB_SRC"

STAGE="$(mktemp -d)"
cp "$LIB_SRC" "$STAGE/$LIBNAME"
"$STRIP_BIN" --strip-unneeded "$STAGE/$LIBNAME"

echo "==> Dynamic section:"
"$READELF" -d "$STAGE/$LIBNAME" | grep -E "NEEDED|SONAME" || true

ALLOWED=' libandroid.so libc.so libcutils.so libdl.so libEGL.so libGLESv1_CM.so libGLESv2.so libGLESv3.so libhardware.so libjnigraphics.so liblog.so libm.so libnativewindow.so libstdc++.so libsync.so libvndksupport.so libvulkan.so libz.so '
BAD=""
while read -r lib; do
  case "$ALLOWED" in
    *" $lib "*) ;;
    *) BAD="$BAD $lib" ;;
  esac
done < <("$READELF" -d "$STAGE/$LIBNAME" | sed -n 's/.*(NEEDED).*\[\(.*\)\].*/\1/p')
if [ -n "$BAD" ]; then
  echo "ERROR: driver depends on libraries that are not on Android:$BAD" >&2
  exit 1
fi

MESA_VER="$(cat "$MESA_DIR/VERSION")"
JQ_FILTER='.driverVersion = $v | .libraryName = $l'
JQ_ARGS=(--arg v "Mesa $MESA_VER ($SHA)" --arg l "$LIBNAME")
if [ -n "$DRIVER_NAME" ]; then
  JQ_FILTER="$JQ_FILTER"' | .name = $n'
  JQ_ARGS+=(--arg n "$DRIVER_NAME")
fi
jq "${JQ_ARGS[@]}" "$JQ_FILTER" "$META_SRC" > "$STAGE/meta.json"

mkdir -p "$OUT_DIR"
ZIP="$OUT_DIR/${ZIP_BASE}.zip"
rm -f "$ZIP"
(cd "$STAGE" && zip -9 "$ZIP" meta.json "$LIBNAME")

unzip -l "$ZIP"
echo "Built: $(basename "$ZIP")"
echo "Repo:  https://github.com/${REPO_SLUG}"
echo "Releases: https://github.com/${REPO_SLUG}/releases"
