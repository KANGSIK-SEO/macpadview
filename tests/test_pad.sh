#!/bin/sh
# pad.sh를 맥 없이 확인한다. 맥 명령(osascript, screencapture ...)은 가짜로 바꿔 끼운다.
#   sh tests/test_pad.sh
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
pad="$root/.claude/skills/padview/scripts/pad.sh"
runner=${PAD_SHELL:-sh}
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
mkdir "$t/bin" "$t/home dir"
export HOME="$t/home dir" LOG="$t/log" PATH="$t/bin:$PATH"

fake() { printf '#!/bin/sh\n%s\n' "$2" > "$t/bin/$1"; chmod +x "$t/bin/$1"; }
fake uname 'echo "${OS_NAME:-Darwin}"'
fake ioreg '[ "${CABLE:-1}" = 1 ] && echo "+-o iPad@01100000  <class IOUSBHostDevice>"; exit 0'
fake pgrep '[ "${QT:-0}" = 1 ]'
fake open 'echo "open $*" >> "$LOG"'
fake osascript 'echo "osascript $*" >> "$LOG"
case "$*" in
*windows.js) [ "${JXA_FAIL:-0}" = 1 ] && exit 1; printf "%b" "${WINS:-}" ;;
*"front window"*) echo "${FRONT:-}" ;;
*"new movie recording"*) [ "${DENY:-0}" = 0 ] ;;
esac'
fake screencapture 'echo "screencapture $*" >> "$LOG"
[ "${NOPERM:-0}" = 1 ] && { echo "could not create image from window" >&2; exit 1; }
for a; do f=$a; done; printf png > "$f"'
fake sips 'echo "sips $*" >> "$LOG"
case "$1" in -g) printf "%s\n  pixelWidth: %s\n  pixelHeight: %s\n" x "${W:-1200}" "${H:-900}" ;; esac'

check() { # 이름, 기대 출력, 기대 종료 코드, 명령
    : > "$LOG"; name=$1 want=$2 code=$3; shift 3
    set +e; got=$(env "$@" "$runner" "$pad" "$cmd" 2>/dev/null); rc=$?; set -e
    got=$(printf '%s' "$got" | tr '\n' '|')
    if [ "$got" = "$want" ] && [ "$rc" = "$code" ]; then echo "ok   $name"
    else echo "FAIL $name: got [$got] rc=$rc, want [$want] rc=$code"; exit 1; fi
}
shot="$HOME/.cache/padview/pad.png"

cmd=open
check "창을 새로 연다" "READY opened|CABLE yes" 0 WINS=
check "이미 열려 있으면 다시 열지 않는다" "READY already_open|CABLE yes" 0 WINS=12
if grep -q 'new movie' "$LOG"; then echo "FAIL 또 열었음"; exit 1; fi
check "자동화를 막으면 앱만 연다" "OPEN_MENU_BY_HAND|CABLE yes" 0 DENY=1
grep -q 'open -a QuickTime Player' "$LOG"
check "케이블이 없으면 알려 준다" "READY opened|CABLE no" 0 CABLE=0

cmd=snap
check "창이 없으면 찍지 않는다" "NO_WINDOW|CABLE yes" 3 WINS=
if grep -q screencapture "$LOG"; then echo "FAIL 찍었음"; exit 1; fi
check "그 창만 찍는다" "OK $shot" 0 WINS=345
grep -q -- "screencapture -x -o -l345 $shot" "$LOG"
if grep -q -- 'sips -Z' "$LOG"; then echo "FAIL 작은 그림을 바꿈"; exit 1; fi
[ "$(ls -ld "$HOME/.cache/padview" | cut -c1-10)" = drwx------ ]
check "큰 그림은 줄인다" "OK $shot" 0 WINS=345 W=2100 H=2900
grep -q -- 'sips -Z 2000' "$LOG"
check "여러 개면 맨 앞 창을 찍고 알린다" "OK $shot|WINDOWS 2" 0 'WINS=9\n8'
grep -q -- '-l9 ' "$LOG"
check "권한이 없으면 예전 그림도 남기지 않는다" "NO_PERMISSION" 4 WINS=345 NOPERM=1
[ ! -e "$shot" ]
check "창 목록을 못 읽으면 QuickTime에 묻는다" "OK $shot" 0 JXA_FAIL=1 QT=1 FRONT=77
grep -q -- '-l77 ' "$LOG"
check "이상한 창 번호는 쓰지 않는다" "NO_WINDOW" 3 JXA_FAIL=1 QT=1 'FRONT=missing value'
check "QuickTime이 꺼져 있으면 켜지 않는다" "NO_WINDOW|CABLE yes" 3 JXA_FAIL=1

cmd=snap; check "다시 찍기" "OK $shot" 0 WINS=1
cmd=close; check "그림을 지운다" "CLEARED" 0 A=1
[ ! -e "$shot" ]
cmd=snap; check "맥이 아니면 멈춘다" "NOT_MAC" 2 OS_NAME=Linux
cmp "$root/skills/padview/scripts/launch.ps1" "$root/.claude/skills/padview/scripts/launch.ps1" && echo "ok   윈도우 실행 파일이 원본과 같다"
