#!/bin/sh
# 맥에서 무선으로 받은 iPad 화면(iMirror 앱의 창)을 한 장 찍는다.
#   pad.sh open   iMirror를 켜고, iPad에서 고를 이름을 알려 준다
#   pad.sh snap   미러링 창만 찍어 ~/.cache/padview/pad.png 에 저장한다
#   pad.sh close  저장한 그림을 지우고 iMirror를 끈다
# 첫 줄에 결과 이름(READY, OK, NO_WINDOW ...)을 출력한다. 뜻은 SKILL.md에 있다.
set -u

here=$(cd "$(dirname "$0")" && pwd)
id=com.erniu.imirror
dir="$HOME/.cache/padview"
shot="$dir/pad.png"
max=2000

[ "$(uname -s)" = Darwin ] || { echo "NOT_MAC"; exit 2; }

running() { pgrep -x iMirror >/dev/null 2>&1; }

find_app() {
    for app in "$HOME/Applications/iMirror.app" "/Applications/iMirror.app"; do
        [ -d "$app" ] && return 0
    done
    return 1
}

print_name() {
    # iPad의 화면 미러링 목록에 나오는 이름. 뒤의 네 글자는 맥마다 다르고, 처음 켤 때 정해진다.
    base=$(defaults read "$id" receiverName 2>/dev/null) || base=iMirror
    tag=$(defaults read "$id" installationTag 2>/dev/null) || tag=
    if [ -n "$tag" ]; then echo "NAME $base-$tag"; else echo "NAME $base"; fi
}

case "${1:-}" in
open)
    find_app || { echo "NOT_INSTALLED"; exit 3; }
    # 이미 켜져 있을 때 다시 열면 영어 안내 창이 뜨므로 그냥 둔다.
    if running; then echo "READY already_running"; print_name; exit 0; fi
    open "$app" || { echo "OPEN_FAILED"; exit 3; }
    tries=0
    until running; do
        tries=$((tries + 1))
        [ "$tries" -gt 20 ] && { echo "OPEN_FAILED"; exit 3; }
        sleep 0.5
    done
    sleep 1
    echo "READY opened"
    print_name
    ;;
snap)
    running || { echo "NOT_RUNNING"; exit 3; }
    ids=$(osascript -l JavaScript "$here/windows.js" 2>/dev/null) || { echo "WINDOW_LIST_FAILED"; exit 5; }
    if [ -z "$ids" ]; then echo "NO_WINDOW"; print_name; exit 3; fi
    win=$(printf '%s\n' "$ids" | head -n 1)
    case "$win" in *[!0-9]*) echo "WINDOW_LIST_FAILED"; exit 5 ;; esac
    mkdir -p "$dir" && chmod 700 "$dir" || exit 1
    rm -f "$shot"
    screencapture -x -o "-l$win" "$shot" 2>/dev/null
    if [ ! -s "$shot" ]; then echo "NO_PERMISSION"; exit 4; fi
    chmod 600 "$shot"
    # 너무 크면 줄인다. sips -Z는 작은 그림을 키우기도 하므로 클 때만 쓴다.
    size=$(sips -g pixelWidth -g pixelHeight "$shot" 2>/dev/null | awk '/pixel/ && $2 > m { m = $2 } END { print m + 0 }')
    if [ "$size" -gt "$max" ]; then sips -Z "$max" "$shot" >/dev/null 2>&1; fi
    echo "OK $shot"
    count=$(printf '%s\n' "$ids" | wc -l | tr -d ' ')
    if [ "$count" -gt 1 ]; then echo "WINDOWS $count"; fi
    ;;
close)
    rm -f "$shot"
    if running; then pkill -x iMirror; fi
    echo "CLOSED"
    ;;
*)
    echo "usage: pad.sh open|snap|close" >&2
    exit 64
    ;;
esac
