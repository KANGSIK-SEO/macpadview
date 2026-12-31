#!/bin/sh
# 맥에서 케이블로 연결한 iPad 화면을 QuickTime Player 창에 띄우고, 그 창만 한 장 찍는다.
#   pad.sh open   QuickTime Player의 동영상 녹화 창을 연다 (녹화는 하지 않는다)
#   pad.sh snap   그 창을 찍어 ~/.cache/padview/pad.png 에 저장한다
#   pad.sh close  저장한 그림을 지운다
# 첫 줄에 결과 이름(READY, OK, NO_WINDOW ...)을 출력한다. 뜻은 SKILL.md에 있다.
set -u

here=$(cd "$(dirname "$0")" && pwd)
dir="$HOME/.cache/padview"
shot="$dir/pad.png"
max=2000

[ "$(uname -s)" = Darwin ] || { echo "NOT_MAC"; exit 2; }

cable() {
    # 충전만 되는 케이블이면 iPad가 여기에 나오지 않는다.
    if ioreg -p IOUSB -w0 2>/dev/null | grep -q 'iPad'; then echo "CABLE yes"; else echo "CABLE no"; fi
}

find_windows() {
    ids=$(osascript -l JavaScript "$here/windows.js" 2>/dev/null) && return 0
    # 창 목록을 못 읽는 macOS라면 QuickTime Player에 직접 물어본다. 꺼져 있을 때 켜지는 않는다.
    pgrep -x 'QuickTime Player' >/dev/null 2>&1 || { ids=; return 0; }
    ids=$(osascript -e 'tell application "QuickTime Player" to get id of front window' 2>/dev/null) || ids=
}

case "${1:-}" in
open)
    find_windows
    if [ -n "$ids" ]; then echo "READY already_open"; cable; exit 0; fi
    if osascript -e 'tell application "QuickTime Player"' -e 'activate' \
                 -e 'new movie recording' -e 'end tell' >/dev/null 2>&1; then
        echo "READY opened"
    else
        # 자동화 허용을 안 한 경우: 앱만 열고 메뉴는 사용자가 누른다.
        open -a 'QuickTime Player' || { echo "NO_QUICKTIME"; exit 3; }
        echo "OPEN_MENU_BY_HAND"
    fi
    cable
    ;;
snap)
    find_windows
    if [ -z "$ids" ]; then echo "NO_WINDOW"; cable; exit 3; fi
    id=$(printf '%s\n' "$ids" | head -n 1)
    case "$id" in *[!0-9]*) echo "NO_WINDOW"; exit 3 ;; esac
    mkdir -p "$dir" && chmod 700 "$dir" || exit 1
    rm -f "$shot"
    screencapture -x -o "-l$id" "$shot" 2>/dev/null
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
    echo "CLEARED"
    ;;
*)
    echo "usage: pad.sh open|snap|close" >&2
    exit 64
    ;;
esac
