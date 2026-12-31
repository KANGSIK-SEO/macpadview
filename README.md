# macpadview

**iPad에 손으로 쓰고, 맥의 클로드에게 바로 물어보세요.**

iPad 화면을 맥에 띄워 두고 "필기 확인해 봐"라고 하면, 클로드가 그 순간의 화면을 보고 답합니다. 사진을 찍어 올릴 필요가 없어요. 글씨는 클로드가 읽고, 이 도구는 화면을 보여 주는 일만 합니다.

[1st0Groom/PadView](https://github.com/1st0Groom/PadView)를 맥과 Claude Code에 맞게 고친 버전입니다. 원작은 윈도우와 ChatGPT용이에요.

> **아직 시험판이에요.** 명령이 도는 순서는 가짜 맥 환경에서 시험했고, 실제 맥과 iPad로는 아직 확인하지 못했습니다.

## 준비물

- macOS 14 이상인 맥과 iPad. 케이블은 필요 없어요.
- 맥과 iPad가 **같은 와이파이**에 있어야 해요.
- [Claude Code](https://code.claude.com/docs/en/overview): 터미널이나 Claude 앱의 Code 탭. 일반 채팅에서는 안 됩니다.

## 설치 (한 번만)

맥에서 **터미널**을 열고 아래를 붙여 넣은 뒤 Enter를 누르세요. 처음에는 앱을 직접 만드느라 시간이 좀 걸려요.

```bash
git clone https://github.com/KANGSIK-SEO/macpadview.git ~/macpadview
bash ~/macpadview/install.sh
```

이미 설치했다면 이 한 줄로 새 버전이 됩니다.

```bash
git -C ~/macpadview pull && bash ~/macpadview/install.sh
```

그다음 Claude Code를 껐다가 다시 여세요. Claude 앱이라면 Code 탭에서 실행 위치를 **Local**로 고릅니다.

### 무엇이 설치되나요?

- **iMirror:** iPad 화면을 맥의 창으로 받는 무료 앱이에요. [공개된 코드](https://github.com/erniu96/iMirror)의 1.2.1 버전을 이 맥에서 직접 만들어 홈 폴더의 `Applications`에 넣습니다. 개인 개발자가 만든 앱이고 Apple의 확인을 받은 앱은 아니에요.
- **클로드 스킬:** `~/.claude/skills/padview`에 들어갑니다.
- 만드는 동안 iMirror가 쓰는 OpenSSL 코드를 공식 GitHub에서 받습니다. 맥에 Apple 개발 도구가 없으면 설치 창이 뜹니다.

## 쓰는 법

1. 클로드에게 **"패드뷰 켜줘"**라고 하세요. 처음에 맥이 로컬 네트워크를 물으면 **허용**을 누릅니다.
2. iPad에서 **제어 센터 > 화면 미러링**을 누르고 **PadView-○○○○**를 고르세요. 뒤의 네 글자는 맥마다 달라요.
3. 처음에는 맥에 뜬 네 자리 숫자를 iPad에 넣으세요. 다음부터는 묻지 않아요.
4. 창이 크면 모서리를 끌어 줄이고 옆으로 옮기세요.
5. iPad에 쓰고 **"필기 확인해 봐"**라고 물어보세요.

이렇게도 물어볼 수 있어요.

- "정답은 말하지 말고, 처음 틀린 줄만 찾아줘."
- "가운데에 4x를 추가했어. 이제 맞아?"
- "다음 단계로 갈 힌트 하나만 줘."

끝나면 **"패드뷰 꺼줘"**라고 하세요. 앱이 꺼지고 미러링도 끝납니다.

## 안 될 때

- **설치하다가 "옛 파일 하나가 남아서"라고 나와요:** Apple 개발 도구를 업데이트할 때 가끔 생기는 일이에요. 화면에 나온 `sudo mv` 한 줄을 붙여 넣은 뒤 설치 명령을 다시 실행하세요. 파일을 지우지 않고 이름만 바꿉니다.
- **화면을 못 찍는다고 해요:** **시스템 설정 > 개인정보 보호 및 보안 > 화면 및 시스템 오디오 녹음**에서 지금 쓰는 앱(터미널 또는 Claude)을 켜고, 그 앱을 다시 여세요.
- **iPad 목록에 PadView가 없어요:** 같은 와이파이인지 보고, 같은 메뉴의 **로컬 네트워크**에서 iMirror가 켜져 있는지 확인하세요. VPN은 끄고, 손님용 와이파이는 피하세요. 그래도 없으면 **시스템 설정 > 일반 > AirDrop 및 Handoff**의 **AirPlay 수신 모드**를 켜 보세요. 일부 macOS에서는 이것이 켜져 있어야 합니다.
- **iPad 화면이 맥 화면을 다 덮어요:** 맥 자체 이름을 고른 거예요. 미러링을 끊고 PadView로 시작하는 이름을 고르세요.
- **"패드뷰 켜줘"를 못 알아들어요:** Claude Code에서 `/padview 켜줘`라고 입력하세요.
- **글씨를 잘못 읽어요:** iPad에서 그 부분을 확대하고 다시 물어보세요.

## 내 화면은 어디로 가나요?

- "확인해 봐"라고 할 때만 미러링 창 하나를 찍습니다. 맥 화면 전체는 찍지 않아요.
- 찍은 그림은 클로드가 읽도록 Anthropic으로 보내집니다. 알림이나 비밀번호가 보이지 않게 해 주세요.
- 맥에는 마지막 한 장만 `~/.cache/padview`에 남고, "패드뷰 꺼줘"라고 하면 지웁니다.
- 새 기기는 맥에 뜬 숫자를 넣어야 연결돼서, 같은 와이파이의 다른 사람이 마음대로 화면을 띄울 수 없어요.

## 지우기

"패드뷰 꺼줘"라고 한 뒤, 홈 폴더의 `Applications/iMirror.app`, `~/.claude/skills/padview`, `~/macpadview` 폴더를 지우세요.

## 윈도우에서 쓰기

원작의 무선 수신기를 그대로 쓰고, 클로드용 설명만 더했습니다. PowerShell에 붙여 넣으세요.

```powershell
git clone https://github.com/KANGSIK-SEO/macpadview.git $HOME\macpadview
New-Item -ItemType Directory -Force $HOME\.claude\skills | Out-Null
Copy-Item -Recurse -Force $HOME\macpadview\.claude\skills\padview $HOME\.claude\skills\
```

"패드뷰 켜줘"라고 하면 원작자의 수신기를 내려받아 실행합니다. 그다음 iPad의 **제어 센터 > 화면 미러링 > PadView**를 고르세요. 이 수신기는 코드 서명이 없는 시험판이라, 믿을 수 있는 집 와이파이에서만 쓰는 게 좋아요. 자세한 내용은 [원작 설명서](README.windows-chatgpt.md)에 있습니다. 윈도우에서도 실제로 돌려 보지는 못했습니다.

## 만든 사람과 라이선스

- 원작: [PadView](https://github.com/1st0Groom/PadView), 1st0Groom. 맥에서 화면을 받는 앱은 [iMirror](https://github.com/erniu96/iMirror)(GPL-3.0, erniu96)이고, 이 저장소에 넣지 않고 설치할 때 받습니다. 원작은 [AirScreen](https://github.com/donerfolk/airscreen)과 [UxPlay](https://github.com/FDH2/UxPlay)를 바탕으로 합니다.
- 이 버전에서 바꾼 것: [CHANGES.md](CHANGES.md)
- 라이선스: 원작과 같은 [GPL-3.0](LICENSE). 보증은 없습니다.

Apple, Anthropic, OpenAI의 공식 제품이 아닙니다.
