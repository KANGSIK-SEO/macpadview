#!/bin/sh
# install.sh를 맥 없이 확인한다. iMirror는 GitHub에서 실제로 받지만, 만드는 단계는 가짜로 바꾼다.
#   sh tests/test_install.sh   (인터넷 필요)
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
mkdir "$t/bin" "$t/home dir"
export LOG="$t/log" REAL_BASH="$(command -v bash)"
h="$t/home dir"

fake() { printf '#!/bin/sh\n%s\n' "$2" > "$t/bin/$1"; chmod +x "$t/bin/$1"; }
fake uname 'echo Darwin'
fake sw_vers 'echo "${VER:-26.2}"'
fake xcode-select 'echo "xcode-select $*" >> "$LOG"; [ "$1" = -p ] && [ "${NOTOOLS:-0}" = 0 ]'
fake defaults 'echo "defaults $*" >> "$LOG"; [ "$1" = write ] || [ "${NAMED:-0}" = 1 ]'
# 받은 iMirror의 install.sh는 실행하지 않고, 불렸는지와 들어 있는 파일만 본다.
fake bash 'case "$1" in */iMirror-*/install.sh)
  [ -f "$1" ] || exit 9
  echo "build dir=$IMIRROR_INSTALL_DIR args=$2" >> "$LOG"
  [ "${BUILDFAIL:-0}" = 1 ] && { echo "error: 만들기 실패 예"; exit 1; }
  mkdir -p "$IMIRROR_INSTALL_DIR/iMirror.app" ;;
*) exec "$REAL_BASH" "$@" ;; esac'

run() { : > "$LOG"; set +e; out=$(env HOME="$h" PATH="$t/bin:$PATH" "$@" "$REAL_BASH" "$root/install.sh" 2>&1); rc=$?; set -e; }
ok() { echo "ok   $1"; }
bad() { echo "FAIL $1"; printf '%s\n' "$out"; cat "$LOG"; exit 1; }

run VER=13.7; [ $rc = 1 ] && [ ! -e "$h/.claude" ] && ok "오래된 macOS면 멈춘다" || bad old
run NOTOOLS=1; [ $rc = 1 ] && grep -q -- '--install' "$LOG" && ok "개발 도구가 없으면 설치 창을 띄우고 멈춘다" || bad tools
run BUILDFAIL=1; [ $rc = 1 ] && [ ! -e "$h/.claude" ] && printf '%s' "$out" | grep -q '만들기 실패 예' && ok "만들기에 실패하면 이유를 보여 준다" || bad fail
run A=1; [ $rc = 0 ] && grep -q "build dir=$h/Applications args=--no-open" "$LOG" && [ -x "$h/.claude/skills/padview/scripts/pad.sh" ] && ok "받아서 만들고 스킬을 넣는다" || bad first
grep -q 'write com.erniu.imirror receiverName PadView' "$LOG" && ok "iPad 목록 이름을 PadView로 정한다" || bad name
[ -z "$(ls -d "$h"/.cache/macpadview/iMirror-* 2>/dev/null)" ] && ok "만들고 남은 폴더를 치운다" || bad clean
echo old > "$h/.claude/skills/padview/SKILL.md"
run NAMED=1; [ $rc = 0 ] && ! grep -q '^build' "$LOG" && ! grep -q 'receiverName PadView' "$LOG" && cmp -s "$root/.claude/skills/padview/SKILL.md" "$h/.claude/skills/padview/SKILL.md" && ok "다시 실행하면 스킬만 새로 바꾼다" || bad again
