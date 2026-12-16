#!/bin/bash
# tools/aa-usb.sh on mksh (the head unit's ksh) with a fake stick and fake /opt/aa, plugin folder and /var/opt/aa.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
SH=$(command -v mksh || command -v ksh)
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
FILES='libNbtAad.so NbtAad.manifest NbtAad.xml NbtAad_ALL_Texts.zip NbtAad_ALL_Images.zip'
mkpay() {  # $1 dir, $2 version
  mkdir -p "$1/plugin" "$1/extra"
  echo "aad $2" > "$1/nbt-aad"; echo "$2" > "$1/VERSION.txt"; echo "kp $2" > "$1/extra/kombi-player"
  for f in $FILES; do echo "$f $2" > "$1/plugin/$f"; done
  printf 'kombi-nav\nkombi-video\n' > "$1/clear-flags.txt"
}
run() {
  env USB_TEST_FAIL="${USB_TEST_FAIL:-}" USB_MNT="$T/mnt" USB_AA="$T/opt/aa" USB_PL="$T/pl/NbtAad" USB_DATA="$T/var" USB_RES="$T/res" USB_LOG="$T/log" \
      USB_LOCK="$T/lock" USB_NOMOUNT=1 "$SH" "$HERE/aa-usb.sh" update test
  cat "$T/res"
}
fail() { echo "FAIL: $*"; cat "$T/log" 2>/dev/null; exit 1; }

# installed: aa-v1.9.131, a flag on
mkdir -p "$T/opt/aa" "$T/pl/NbtAad" "$T/var"
echo "aad old" > "$T/opt/aa/nbt-aad"; echo aa-v1.9.131 > "$T/opt/aa/VERSION.txt"
for f in $FILES; do echo "$f old" > "$T/pl/NbtAad/$f"; done
touch "$T/var/kombi-nav" "$T/var/usb-aa"

# 1. no stick
mkdir -p "$T/mnt"
run | grep -q "^fail no USB stick" || fail "no stick"
# 2. stick without a payload
mkdir -p "$T/mnt/umass0"
run | grep -q "^fail no androidauto/" || fail "empty stick"
# 3. two payloads: the higher one (aa-v1.9.133-r2 over aa-v1.9.133) is installed
mkpay "$T/mnt/umass0/mini-aa-payload-v1.9.133/androidauto" aa-v1.9.133
mkpay "$T/mnt/umass0/x/mini-aa-payload-v1.9.133-r2/androidauto" aa-v1.9.133-r2
mkdir -p "$T/mnt/umass0/broken/androidauto"; echo x > "$T/mnt/umass0/broken/androidauto/VERSION.txt"
run | grep -q "^ok aa-v1.9.133-r2 installed" || fail "install"
grep -q "aad aa-v1.9.133-r2" "$T/opt/aa/nbt-aad" || fail "daemon"
grep -q "aad old" "$T/opt/aa/nbt-aad.old" || fail "daemon .old"
for f in $FILES; do grep -q "aa-v1.9.133-r2" "$T/pl/NbtAad/$f" || fail "plugin $f"; grep -q old "$T/opt/aa/NbtAad.old/$f" || fail "plugin .old $f"; done
grep -q "kp aa-v1.9.133-r2" "$T/opt/aa/kombi-player" || fail "extra"
[ "$(cat "$T/opt/aa/VERSION.txt")" = aa-v1.9.133-r2 ] || fail "VERSION"
[ ! -f "$T/var/kombi-nav" ] && [ -f "$T/var/usb-aa" ] || fail "flags"
ls "$T/mnt/umass0"/mini_aa_update_*.log >/dev/null || fail "log on the stick"
[ ! -f "$T/lock" ] || fail "lock left"
# 4. a failing copy puts the previous version back
echo "aad keep" > "$T/opt/aa/nbt-aad"; for f in $FILES; do echo "$f keep" > "$T/pl/NbtAad/$f"; done
rm -rf "$T/mnt/umass0/x"   # only aa-v1.9.133 left
out=$(USB_TEST_FAIL=NbtAad_ALL_Texts.zip run)
echo "$out" | grep -q "^fail aa-v1.9.133 not installed" || fail "failure expected: $out"
grep -q "aad keep" "$T/opt/aa/nbt-aad" || fail "daemon not put back"
for f in $FILES; do grep -q keep "$T/pl/NbtAad/$f" || fail "plugin not put back $f"; done
echo "TEST-AA-USB OK ($SH)"
