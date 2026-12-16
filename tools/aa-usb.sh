#!/bin/ksh
# AA HUD 고급설정 → "Android Auto USB 업데이트" (2026-12-16): 컴퓨터·휴대폰 없이 USB 로 Android Auto(NBT-AAD, MINI용 커스텀)를 업데이트.
# AA-Custom 의 tools/aa-usb.sh. AA HUD 의 두 빌드(AA_HUD_CUSTOM, AA_HUD_WIDE_VIEW)가 이 파일을 메뉴 플러그인 안에 문자열로 넣는다.
#
#   aa-usb.sh update [who]
#
# USB 맨 위에 둘 것: AA-Custom 릴리스의 mini-aa-payload-<태그>.zip 을 푼 폴더(이름 아무거나). 그 안이나 한두 단계 아래에 androidauto/
# (androidauto/nbt-aad, androidauto/plugin/<5개>, androidauto/VERSION.txt, 있으면 extra/·clear-flags.txt). 여러 개면 가장 높은 버전.
# USB 맨 위에 androidauto/ 가 바로 있어도 됨.
#
# 설치는 앱(AaInstallEngine 의 aa.sh install)과 같은 순서·같은 경로. 다른 점 하나: 이 스크립트는 메뉴가 부탁해서 nbt-aad 안(AA HUD 의
# libaahud) 에서 뜨므로 nbt-aad 를 멈추지 않는다 — 쓰는 중인 파일은 덮어쓰지 않고 .old 로 옮긴 뒤 복사(공식 updating.md 의 규칙),
# 새 버전은 헤드유닛을 다시 켜면 적용. 중간에 실패하면 옮겨 둔 이전 것을 되돌린다.
#
# 메뉴 ↔ 스크립트: 메뉴(HMI)가 이 스크립트를 /dev/shmem/aahud-usb.sh 로 쓰고 요청 파일(/dev/shmem/aahud-usbreq)을 쓰면 nbt-aad 안의
# AA HUD 가 실행. 결과: /dev/shmem/aahud-usb.result ("run ..." 다음 "ok ..." / "fail ..."), 과정: /dev/shmem/aahud-usb.log
# (USB 에도 mini_aa_update_<시각>.log 로 복사).
unset LD_PRELOAD   # nbt-aad 의 LD_PRELOAD(libaahud)를 물려받지 않게(옮기는 중 명령이 실패하는 일, PirouetteFlip 실차)
PATH=/bin:/usr/bin:/sbin:/usr/sbin:/proc/boot:$PATH
export PATH
ACT=$1
WHO=${2:-?}
RES=${USB_RES:-/dev/shmem/aahud-usb.result}
LOG=${USB_LOG:-/dev/shmem/aahud-usb.log}
LOCK=${USB_LOCK:-/dev/shmem/aahud-usb.lock}
MNT=${USB_MNT:-/mnt}                                  # USB_*: PC 시험용
AA=${USB_AA:-/opt/aa}
PL=${USB_PL:-/opt/hmi/ID5/data/ro/Plugins/NbtAad}
DATA=${USB_DATA:-/var/opt/aa}
FILES='libNbtAad.so NbtAad.manifest NbtAad.xml NbtAad_ALL_Texts.zip NbtAad_ALL_Images.zip'

log() { echo "aa-usb.sh ($WHO): $*" >> $LOG; }
result() { echo "$*" > $RES; log "$*"; }

take_lock() { ( set -C; echo $$ > $LOCK ) 2>/dev/null; }
if ! take_lock; then
  op=$(cat $LOCK 2>/dev/null)
  if [ -n "$op" ] && [ "$op" != "$$" ] && kill -0 "$op" 2>/dev/null; then
    result "fail another run ($op) is going on"
    exit 0
  fi
  rm -f $LOCK
  take_lock || log "no lock ($LOCK): going on without it"
fi
trap 'rm -f $LOCK' 0
result "run $ACT"

usb_dirs() { for d in $MNT/umass*; do [ -d "$d" ] && echo "$d"; done; }
stamp() { s=$(date +%m%d_%H%M 2>/dev/null); [ -n "$s" ] && echo "$s" || echo "x$$"; }
fsize() {
  set -f
  set -- $(ls -ld "$1" 2>/dev/null)
  set +f
  case $5 in [0-9]*) echo "$5"; return 0 ;; esac
  wc -c < "$1" 2>/dev/null | tr -d ' '
}
# "aa-v1.9.133-r2" -> 1 09 133 02 (r 없는 것은 r1): 높은 쪽이 새것
vkey() {
  v=$1
  v=${v#*[Vv]}
  r=${v#*-r}
  [ "$r" = "$v" ] && r=1
  r=${r%%[!0-9]*}
  v=${v%%[!0-9.]*}
  a=${v%%.*}; t=${v#"$a"}; t=${t#.}
  b=${t%%.*}; t=${t#"$b"}; t=${t#.}
  c=${t%%.*}
  while [ "${a#0}" != "$a" ]; do a=${a#0}; done
  while [ "${b#0}" != "$b" ]; do b=${b#0}; done
  while [ "${c#0}" != "$c" ]; do c=${c#0}; done
  while [ "${r#0}" != "$r" ]; do r=${r#0}; done
  echo $(( ${a:-0} * 100000000 + ${b:-0} * 1000000 + ${c:-0} * 100 + ${r:-0} ))
}
complete() {  # $1 = androidauto 폴더
  [ -f "$1/VERSION.txt" ] && [ -f "$1/nbt-aad" ] || return 1
  for f in $FILES; do [ -f "$1/plugin/$f" ] || return 1; done
  return 0
}
same() { [ "$(fsize "$1")" = "$(fsize "$2")" ] && { ! command -v cmp >/dev/null 2>&1 || cmp -s "$1" "$2"; }; }

# 경로가 있는 파티션을 쓰기 모드로(앱 aa.sh 의 rw_for 와 같음)
rw_for() {
  [ -n "$USB_NOMOUNT" ] && return 0
  out=$(df -P "$1" 2>/dev/null); n=0; mp=
  while read a b c d e f; do n=$((n+1)); if [ $n -eq 2 ]; then mp=$f; fi; done <<EOF
$out
EOF
  case "$mp" in /*) ;; *) mp=/fs/sda0 ;; esac
  mount -o remount rw "$mp" 2>/dev/null && log "update: $mp read-write" || log "update: remount $mp failed (may already be writable)"
}

MOVED_D=0; MOVED_P=0
restore() {
  if [ $MOVED_P = 1 ]; then rm -rf "$PL"; mv "$AA/NbtAad.old" "$PL" && log "update: plugin folder put back"; fi
  if [ $MOVED_D = 1 ]; then rm -f "$AA/nbt-aad"; mv "$AA/nbt-aad.old" "$AA/nbt-aad" && log "update: nbt-aad put back"; fi
}
bad() { log "update: $*"; restore; return 1; }

install_from() {  # $1 = androidauto 폴더
  S=$1
  rw_for "$AA"
  rw_for "${PL%/*}"
  : > "$AA/.wtest" 2>/dev/null || { bad "$AA is not writable"; return 1; }
  rm -f "$AA/.wtest"
  rm -rf "$AA/nbt-aad.old"
  if [ -f "$AA/nbt-aad" ]; then mv "$AA/nbt-aad" "$AA/nbt-aad.old" || { bad "nbt-aad could not be moved aside"; return 1; }; MOVED_D=1; fi
  cp "$S/nbt-aad" "$AA/nbt-aad" || { bad "nbt-aad copy failed"; return 1; }
  chmod 755 "$AA/nbt-aad"
  same "$S/nbt-aad" "$AA/nbt-aad" || { bad "nbt-aad copied differently (the stick?)"; return 1; }
  log "update: daemon $AA/nbt-aad"
  rm -rf "$AA/NbtAad.old"
  if [ -d "$PL" ]; then mv "$PL" "$AA/NbtAad.old" || { bad "the plugin folder could not be moved aside"; return 1; }; MOVED_P=1; fi
  mkdir -p "$PL" || { bad "cannot make $PL"; return 1; }
  for f in $FILES; do
    { [ "$f" != "$USB_TEST_FAIL" ] && cp "$S/plugin/$f" "$PL/$f"; } || { bad "$f copy failed"; return 1; }   # USB_TEST_FAIL: test only
    chmod 644 "$PL/$f"
    same "$S/plugin/$f" "$PL/$f" || { bad "$f copied differently (the stick?)"; return 1; }
  done
  log "update: plugin $PL (5 files)"
  rm -f "$AA/.mini-aa-extra.new"
  if [ -d "$S/extra" ]; then
    for f in "$S"/extra/*; do
      [ -f "$f" ] || continue; n=${f##*/}
      rm -f "$AA/$n.old"; [ -f "$AA/$n" ] && mv "$AA/$n" "$AA/$n.old"
      cp "$f" "$AA/$n" || { bad "$n copy failed"; return 1; }
      chmod 755 "$AA/$n"
      echo "$n" >> "$AA/.mini-aa-extra.new"; log "update: helper $AA/$n"
    done
  fi
  if [ -f "$AA/.mini-aa-extra.new" ]; then mv "$AA/.mini-aa-extra.new" "$AA/.mini-aa-extra"; else : > "$AA/.mini-aa-extra"; fi
  cp "$S/VERSION.txt" "$AA/VERSION.txt" 2>/dev/null
  MOVED_D=0; MOVED_P=0
  if [ -f "$S/pf_aa" ] && [ -z "$USB_NOMOUNT" ]; then   # firewall rules: old releases only (newer nbt-aad installs them itself), as aa.sh
    cp "$S/pf_aa" /dev/shmem/pf_aa && chmod 755 /dev/shmem/pf_aa && /dev/shmem/pf_aa --install >> $LOG 2>&1
    log "update: pf_aa --install done"
  fi
  mkdir -p "$DATA" 2>/dev/null
  [ -f "$DATA/vehicle" ] || echo mini > "$DATA/vehicle" 2>/dev/null
  if [ -f "$S/clear-flags.txt" ]; then
    k=0
    while read f; do
      case "$f" in ''|*[!a-z0-9-]*) continue ;; esac
      if [ -f "$DATA/$f" ]; then rm -f "$DATA/$f" && k=$((k+1)); fi
    done < "$S/clear-flags.txt"
    log "update: Cluster & HUD settings off ($k cleared)"
  fi
  sync 2>/dev/null
  return 0
}

update() {
  best= bestk=-1 bestv=
  for u in $(usb_dirs); do
    for c in "$u/androidauto" "$u"/*/androidauto "$u"/*/*/androidauto; do
      [ -d "$c" ] || continue
      if ! complete "$c"; then log "update: $c is not a complete payload (VERSION.txt, nbt-aad, plugin/ 5 files)"; continue; fi
      read -r v < "$c/VERSION.txt"
      k=$(vkey "$v")
      log "update: found $c ($v)"
      if [ "$k" -gt "$bestk" ]; then best=$c; bestk=$k; bestv=$v; fi
    done
  done
  if [ -z "$best" ]; then
    if [ -n "$(usb_dirs)" ]; then result "fail no androidauto/ folder (an unzipped mini-aa-payload) on the USB stick"
    else result "fail no USB stick ($MNT/umass*)"; fi
    return 1
  fi
  u=$best
  for t in $(usb_dirs); do case "$best" in "$t"/*) u=$t ;; esac; done
  cur=; [ -f "$AA/VERSION.txt" ] && read -r cur < "$AA/VERSION.txt"
  log "update: installing $bestv from $best (installed: ${cur:-unknown})"
  if install_from "$best"; then ok=1; else ok=; fi
  ts=$(stamp)
  cp $LOG "$u/mini_aa_update_$ts.log" 2>/dev/null || log "update: the log could not be copied to $u"
  if [ -n "$ok" ]; then
    result "ok $bestv installed: restart the head unit to apply"
    return 0
  fi
  result "fail $bestv not installed (the previous version kept): see mini_aa_update_$ts.log on the stick"
  return 1
}

case "$ACT" in
  update) update ;;
  *) result "fail unknown action '$ACT'" ;;
esac
exit 0
