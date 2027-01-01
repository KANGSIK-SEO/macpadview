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

# 만들기에 실패하면, 뒤에 이어지는 오류 말고 맨 처음 오류와 개발 도구 버전을 보여 준다.
# 버전과 파일 이름을 읽기만 하고 아무것도 바꾸지 않는다.
explain_failure() {
    tools=$(xcode-select -p 2>/dev/null || true)
    printf '\n=== 여기부터 복사하세요 ===\n'
    echo "macOS: $(sw_vers -productVersion) ($(sw_vers -buildVersion 2>/dev/null || true)) $(uname -m)"
    echo "개발 도구 위치: $tools"
    echo "개발 도구 버전: $(pkgutil --pkg-info=com.apple.pkg.CLTools_Executables 2>/dev/null | sed -n 's/^version: //p')"
    echo "swift: $(xcrun swiftc --version 2>/dev/null | head -n 1)"
    echo "SDK: $(xcrun --sdk macosx --show-sdk-version 2>/dev/null || true) $(xcrun --sdk macosx --show-sdk-path 2>/dev/null || true)"
    # 아래 두 줄의 ls는 사람이 읽을 이름만 보여 주므로 특수한 파일 이름을 걱정하지 않는다.
    # shellcheck disable=SC2012
    echo "있는 SDK: $(ls "$tools/SDKs" 2>/dev/null | tr '\n' ' ')"
    # shellcheck disable=SC2010
    echo "swift 폴더: $(ls "$tools/usr/include/swift" 2>/dev/null | grep modulemap | tr '\n' ' ')"
    echo "처음 오류:"
    grep -n 'error:' "$log" | grep -v 'could not build module' | head -n 6 || true
    grep -n 'could not build module' "$log" | head -n 2 || true
    echo "=== 여기까지 ==="
    if grep -q "redefinition of module 'SwiftBridging'" "$log"; then
        echo "까닭: 맥의 Apple 개발 도구 안에 같은 것을 정하는 파일이 두 개 있어서 멈췄어요."
    elif grep -q 'SDK is not supported by the compiler' "$log"; then
        echo "까닭: Apple 개발 도구 안의 두 부분(swift와 SDK)이 서로 다른 버전이라 멈췄어요."
    fi
}

# Apple 개발 도구를 업데이트할 때 옛 module.modulemap이 남으면, 새 bridging.modulemap과 겹쳐서
# Swift로 아무 맥 앱도 만들 수 없다. 두 파일이 모두 SwiftBridging을 정의할 때만 그렇다고 본다.
# 관리자 암호가 필요한 일이라 여기서 고치지 않고, 되돌릴 수 있는 명령을 보여 주기만 한다.
stop_if_leftover() {
    dir="$(xcode-select -p)/usr/include/swift"
    old="$dir/module.modulemap"
    for file in "$old" "$dir/bridging.modulemap"; do
        grep -q 'module SwiftBridging' "$file" 2>/dev/null || return 0
    done
    cat >&2 <<HELP

Apple 개발 도구를 업데이트할 때 옛 파일 하나가 남아서, 지금은 앱을 만들 수 없어요.
아래 한 줄을 붙여 넣으면 그 파일의 이름만 바꿔 둡니다. 지우지 않아요.
맥 암호를 물으면 입력하세요. 입력하는 동안 글자가 안 보이는 게 정상이에요.

sudo mv "$old" "$old.old"

그다음 이 설치 명령을 다시 실행하세요.

bash "$here/install.sh"

(되돌리려면: sudo mv "$old.old" "$old")
HELP
    exit 1
}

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
    stop_if_leftover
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
        explain_failure >&2
        stop "iMirror를 만들지 못했어요. '=== 여기부터' 아래를 복사해서 클로드에게 보내 주세요."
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
