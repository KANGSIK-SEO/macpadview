#!/bin/bash
# 맥에 macpadview를 설치하거나 업데이트한다.
#   bash ~/macpadview/install.sh
# 하는 일:
#   1. iMirror(무료, GPL-3.0)의 정해 둔 버전을 GitHub에서 받아 이 맥에서 직접 만든다.
#   2. 만든 앱을 ~/Applications에 넣는다. 관리자 암호는 필요 없다.
#   3. 클로드용 스킬을 ~/.claude/skills/padview에 복사한다.
set -euo pipefail

REPO=https://github.com/erniu96/iMirror.git
COMMIT=950d3404d782a674cb430fe64a336f5beae8f344 # iMirror 1.2.1
ID=com.erniu.imirror

here=$(cd "$(dirname "$0")" && pwd)
apps="$HOME/Applications"
app="$apps/iMirror.app"
work="$HOME/.cache/macpadview"
mark="$work/installed-commit"
src="$work/iMirror-$COMMIT"
log="$work/install.log"

stop() { printf '\n멈췄어요: %s\n' "$1" >&2; exit 1; }

[ "$(uname -s)" = Darwin ] || stop "이 설치는 맥에서만 돼요."
version=$(sw_vers -productVersion)
[ "${version%%.*}" -ge 14 ] || stop "macOS 14 이상이 필요해요. 지금은 $version 이에요."
if ! xcode-select -p >/dev/null 2>&1; then
    xcode-select --install >/dev/null 2>&1 || true
    stop "Apple 개발 도구가 필요해요. 방금 뜬 창에서 '설치'를 누르고, 끝나면 이 명령을 다시 실행하세요."
fi

mkdir -p "$work"
if [ -d "$app" ] && [ "$(cat "$mark" 2>/dev/null || true)" = "$COMMIT" ]; then
    echo "1/2 iMirror는 이미 설치돼 있어요."
else
    echo "1/2 iMirror를 받아서 만들고 있어요. 처음에는 시간이 좀 걸려요. 이 창을 닫지 마세요."
    if [ "$(git -C "$src" rev-parse HEAD 2>/dev/null || true)" != "$COMMIT" ]; then
        mkdir -p "$src"
        git init -q "$src"
        git -C "$src" fetch -q --depth 1 "$REPO" "$COMMIT" || stop "iMirror를 받지 못했어요. 인터넷 연결을 확인하고 다시 실행하세요."
        git -C "$src" checkout -q --detach FETCH_HEAD
    fi
    # 받은 것이 검토한 버전과 똑같은지 확인한다.
    [ "$(git -C "$src" rev-parse HEAD)" = "$COMMIT" ] || stop "받은 iMirror가 정해 둔 버전과 달라요."
    if ! IMIRROR_INSTALL_DIR="$apps" bash "$src/install.sh" --no-open >"$log" 2>&1; then
        tail -n 15 "$log" >&2
        stop "iMirror를 만들지 못했어요. 위에 나온 글을 클로드에게 그대로 보내 주세요."
    fi
    echo "$COMMIT" > "$mark"
    rm -rf "$HOME/.cache/macpadview/iMirror-$COMMIT"
fi

# iPad 목록에 PadView로 보이게 하고, 영어로 된 처음 안내 창은 건너뛴다. 이미 정한 이름은 바꾸지 않는다.
defaults read "$ID" receiverName >/dev/null 2>&1 || defaults write "$ID" receiverName PadView
defaults write "$ID" hasCompletedOnboarding -bool true

echo "2/2 클로드 스킬을 복사하고 있어요."
mkdir -p "$HOME/.claude/skills"
cp -R "$here/.claude/skills/padview" "$HOME/.claude/skills/"

cat <<'DONE'

설치가 끝났어요.
Claude Code를 껐다가 다시 열고 "패드뷰 켜줘"라고 하세요.
DONE
