#!/bin/sh
# install.sh를 맥 없이 확인한다. iMirror는 GitHub에서 실제로 받지만, 만드는 단계는 가짜로 바꾼다.
#   sh tests/test_install.sh   (인터넷 필요)
# shellcheck disable=SC2015,SC2016  # ok는 실패하지 않아 A && ok || bad로 써도 되고, 작은따옴표 안의 $는 가짜 명령에서 풀린다
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
mkdir "$t/bin" "$t/home dir"
REAL_BASH=$(command -v bash)
export LOG="$t/log" REAL_BASH
h="$t/home dir"
export TOOLS="$t/dev tools"; maps="$TOOLS/usr/include/swift"; mkdir -p "$maps"

fake() { printf '#!/bin/sh\n%s\n' "$2" > "$t/bin/$1"; chmod +x "$t/bin/$1"; }
fake uname 'echo Darwin'
fake sudo 'echo "sudo $*" >> "$LOG"; exit 1'
fake sw_vers 'echo "${VER:-26.2}"'
fake xcode-select 'echo "xcode-select $*" >> "$LOG"; [ "$1" = -p ] && [ "${NOTOOLS:-0}" = 0 ] && echo "$TOOLS"'
fake defaults 'echo "defaults $*" >> "$LOG"; [ "$1" = write ] || [ "${NAMED:-0}" = 1 ]'
fake xcrun 'case "$*" in *swiftc*) echo "Apple Swift version 6.9 (가짜)" ;; *show-sdk-version) echo 26.9 ;; *) echo /fake/MacOSX.sdk ;; esac'
fake pkgutil 'echo "version: 26.9.0.0.1"'
export FAILLOG="$t/faillog"
{ echo "x.modulemap:13:8: error: redefinition of module 'SwiftBridging'"; i=0; while [ $i -lt 40 ]; do echo "y.h:4:9: error: could not build module 'Cocoa'"; i=$((i+1)); done; } > "$FAILLOG"
# 받은 iMirror의 install.sh는 실행하지 않고, 불렸는지와 들어 있는 파일만 본다.
fake bash 'case "$1" in */iMirror-*/install.sh)
  [ -f "$1" ] || exit 9
  echo "build dir=$IMIRROR_INSTALL_DIR args=$2" >> "$LOG"
  [ "${BUILDFAIL:-0}" = 1 ] && { cat "$FAILLOG"; exit 1; }
  mkdir -p "$IMIRROR_INSTALL_DIR/iMirror.app" ;;
*) exec "$REAL_BASH" "$@" ;; esac'

run() { : > "$LOG"; set +e; out=$(env HOME="$h" PATH="$t/bin:$PATH" "$@" "$REAL_BASH" "$root/install.sh" 2>&1); rc=$?; set -e; }
ok() { echo "ok   $1"; }
bad() { echo "FAIL $1"; printf '%s\n' "$out"; cat "$LOG"; exit 1; }

run VER=13.7; [ $rc = 1 ] && [ ! -e "$h/.claude" ] && ok "오래된 macOS면 멈춘다" || bad old
run NOTOOLS=1; [ $rc = 1 ] && grep -q -- '--install' "$LOG" && ok "개발 도구가 없으면 설치 창을 띄우고 멈춘다" || bad tools
# 옛 파일이 남은 경우: 두 파일이 모두 SwiftBridging을 정의할 때만 멈춘다
echo 'module SwiftBridging {}' > "$maps/bridging.modulemap"; echo 'module SwiftBridging {}' > "$maps/module.modulemap"
run A=1; [ $rc = 1 ] && printf '%s' "$out" | grep -qF "sudo mv \"$maps/module.modulemap\" \"$maps/module.modulemap.old\"" && ! grep -q '^build\|^sudo' "$LOG" && [ -e "$maps/module.modulemap" ] && ok "옛 파일이 남았으면 받기 전에 멈추고 방법만 알려 준다" || bad leftover
mv "$maps/module.modulemap" "$maps/module.modulemap.old"
run BUILDFAIL=1; [ $rc = 1 ] && grep -q '^build' "$LOG" && ok "이름을 바꾸면 다음 단계로 넘어간다" || bad renamed
echo 'module Other {}' > "$maps/module.modulemap"
run BUILDFAIL=1; [ $rc = 1 ] && grep -q '^build' "$LOG" && ok "다른 내용의 파일이면 막지 않는다" || bad other
run BUILDFAIL=1; [ $rc = 1 ] && [ ! -e "$h/.claude" ] && printf '%s' "$out" | grep -q "1:.*redefinition of module 'SwiftBridging'" && ok "만들기에 실패하면 맨 처음 오류를 보여 준다" || bad fail
printf '%s' "$out" | grep -q 'swift: Apple Swift version 6.9' && printf '%s' "$out" | grep -q '까닭: 맥의 Apple 개발 도구' && ok "개발 도구 버전과 까닭을 말한다" || bad why
echo "z.swift:1: error: 처음 보는 오류" > "$FAILLOG"
run BUILDFAIL=1; [ $rc = 1 ] && printf '%s' "$out" | grep -q '처음 보는 오류' && ! printf '%s' "$out" | grep -q '까닭:' && ok "모르는 오류는 까닭을 지어내지 않는다" || bad unknown
run A=1; [ $rc = 0 ] && grep -q "build dir=$h/Applications args=--no-open" "$LOG" && [ -x "$h/.claude/skills/padview/scripts/pad.sh" ] && ok "받아서 만들고 스킬을 넣는다" || bad first
grep -q 'write com.erniu.imirror receiverName PadView' "$LOG" && ok "iPad 목록 이름을 PadView로 정한다" || bad name
[ -z "$(ls -d "$h"/.cache/macpadview/iMirror-* 2>/dev/null)" ] && ok "만들고 남은 폴더를 치운다" || bad clean
echo old > "$h/.claude/skills/padview/SKILL.md"
run NAMED=1; [ $rc = 0 ] && ! grep -q '^build' "$LOG" && ! grep -q 'receiverName PadView' "$LOG" && cmp -s "$root/.claude/skills/padview/SKILL.md" "$h/.claude/skills/padview/SKILL.md" && ok "다시 실행하면 스킬만 새로 바꾼다" || bad again
