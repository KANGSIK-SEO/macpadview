#!/bin/sh
# pad.sh를 맥 없이 확인한다. 맥 명령(osascript, screencapture ...)은 가짜로 바꿔 끼운다.
#   sh tests/test_pad.sh
# shellcheck disable=SC2016  # 작은따옴표 안의 $는 가짜 명령이 실행될 때 풀린다
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
pad="$root/.claude/skills/padview/scripts/pad.sh"
runner=${PAD_SHELL:-sh}
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
mkdir "$t/bin" "$t/home dir"
export HOME="$t/home dir" LOG="$t/log" ON="$t/on" PATH="$t/bin:$PATH"
app="$HOME/Applications/iMirror.app"

fake() { printf '#!/bin/sh\n%s\n' "$2" > "$t/bin/$1"; chmod +x "$t/bin/$1"; }
fake uname 'echo "${OS_NAME:-Darwin}"'
fake sleep 'exit 0'
fake pgrep '[ -e "$ON" ]'
fake pkill 'echo "pkill $*" >> "$LOG"; rm -f "$ON"'
fake open 'echo "open $*" >> "$LOG"; [ "${STUCK:-0}" = 1 ] || touch "$ON"'
fake defaults 'case "$3" in receiverName) echo PadView ;; installationTag) [ "${NOTAG:-0}" = 0 ] && echo A7K2 ;; esac'
fake osascript 'echo "osascript $*" >> "$LOG"; [ "${JXA_FAIL:-0}" = 1 ] && exit 1; printf "%b" "${WINS:-}"'
fake screencapture 'echo "screencapture $*" >> "$LOG"
[ "${NOPERM:-0}" = 1 ] && { echo "could not create image from window" >&2; exit 1; }
for a; do f=$a; done; printf png > "$f"'
fake sips 'echo "sips $*" >> "$LOG"
case "$1" in -g) printf "%s\n  pixelWidth: %s\n  pixelHeight: %s\n" x "${W:-1200}" "${H:-900}" ;; esac'

check() { # 이름, 기대 출력, 기대 종료 코드, 바꿀 값
    : > "$LOG"; name=$1 want=$2 code=$3; shift 3
    set +e; got=$(env "$@" "$runner" "$pad" "$cmd" 2>/dev/null); rc=$?; set -e
    got=$(printf '%s' "$got" | tr '\n' '|')
    if [ "$got" = "$want" ] && [ "$rc" = "$code" ]; then echo "ok   $name"
    else echo "FAIL $name: got [$got] rc=$rc, want [$want] rc=$code"; exit 1; fi
}
no() { if grep -q -- "$1" "$LOG"; then echo "FAIL $2"; exit 1; fi; }
shot="$HOME/.cache/padview/pad.png"

cmd=open
check "설치 전이면 알려 준다" "NOT_INSTALLED" 3 A=1
mkdir -p "$app"
check "앱을 켜고 이름을 알려 준다" "READY opened|NAME PadView-A7K2" 0 A=1
grep -q "open $app" "$LOG"
check "켜져 있으면 다시 열지 않는다" "READY already_running|NAME PadView-A7K2" 0 A=1
no '^open' "또 열었음"
check "이름 꼬리를 모르면 앞부분만 말한다" "READY already_running|NAME PadView" 0 NOTAG=1
rm "$ON"
check "앱이 안 켜지면 멈춘다" "OPEN_FAILED" 3 STUCK=1

cmd=snap
check "꺼져 있으면 찍지 않는다" "NOT_RUNNING" 3 WINS=345
no screencapture "찍었음"
touch "$ON"
check "iPad가 없으면 찍지 않는다" "NO_WINDOW|NAME PadView-A7K2" 3 WINS=
no screencapture "찍었음"
check "그 창만 찍는다" "OK $shot" 0 WINS=345
grep -q -- "screencapture -x -o -l345 $shot" "$LOG"
no 'sips -Z' "작은 그림을 바꿈"
# shellcheck disable=SC2012  # 권한 글자만 본다 (stat은 맥과 리눅스의 옵션이 다르다)
[ "$(ls -ld "$HOME/.cache/padview" | cut -c1-10)" = drwx------ ]
check "큰 그림은 줄인다" "OK $shot" 0 WINS=345 W=2100 H=2900
grep -q -- 'sips -Z 2000' "$LOG"
check "여러 개면 맨 앞 창을 찍고 알린다" "OK $shot|WINDOWS 2" 0 'WINS=9\n8'
grep -q -- '-l9 ' "$LOG"
check "권한이 없으면 예전 그림도 남기지 않는다" "NO_PERMISSION" 4 WINS=345 NOPERM=1
[ ! -e "$shot" ]
check "창 목록을 못 읽으면 찍지 않는다" "WINDOW_LIST_FAILED" 5 JXA_FAIL=1
no screencapture "찍었음"
check "이상한 창 번호는 쓰지 않는다" "WINDOW_LIST_FAILED" 5 'WINS=missing value'
no screencapture "찍었음"

check "다시 찍기" "OK $shot" 0 WINS=1
cmd=close; check "그림을 지우고 앱을 끈다" "CLOSED" 0 A=1
grep -q 'pkill -x iMirror' "$LOG"; [ ! -e "$shot" ]; [ ! -e "$ON" ]
check "꺼져 있어도 괜찮다" "CLOSED" 0 A=1
no pkill "없는 앱을 끄려 함"
cmd=snap; check "맥이 아니면 멈춘다" "NOT_MAC" 2 OS_NAME=Linux
cmp "$root/skills/padview/scripts/launch.ps1" "$root/.claude/skills/padview/scripts/launch.ps1" && echo "ok   윈도우 실행 파일이 원본과 같다"
