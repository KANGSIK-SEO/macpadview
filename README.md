# macpadview

**iPad에 손으로 쓰고, 맥의 클로드에게 바로 물어보세요.**

iPad 화면을 맥에 띄워 두고 "필기 확인해 봐"라고 하면, 클로드가 그 순간의 화면을 보고 답합니다. 사진을 찍어 올릴 필요가 없어요. 글씨는 클로드가 읽고, 이 도구는 화면을 보여 주는 일만 합니다.

[1st0Groom/PadView](https://github.com/1st0Groom/PadView)를 맥과 Claude Code에 맞게 고친 버전입니다. 원작은 윈도우와 ChatGPT용이에요.

> **아직 시험판이에요.** 명령이 도는 순서는 가짜 맥 환경에서 시험했고, 실제 맥과 iPad로는 아직 확인하지 못했습니다.

## 준비물

- 맥과 iPad
- 둘을 잇는 USB 케이블 (충전만 되는 케이블은 안 돼요)
- [Claude Code](https://code.claude.com/docs/en/overview): 터미널이나 Claude 앱의 Code 탭. 일반 채팅에서는 안 됩니다.

## 설치 (한 번만)

맥에서 **터미널**을 열고 아래를 붙여 넣은 뒤 Enter를 누르세요.

```bash
git clone https://github.com/KANGSIK-SEO/macpadview.git ~/macpadview
mkdir -p ~/.claude/skills
cp -R ~/macpadview/.claude/skills/padview ~/.claude/skills/
```

그다음 Claude Code를 껐다가 다시 여세요. Claude 앱이라면 Code 탭에서 실행 위치를 **Local**로 고릅니다.

## 쓰는 법

1. iPad를 케이블로 맥에 연결하고 잠금을 푸세요. **이 컴퓨터를 신뢰하겠습니까?**가 나오면 **신뢰**를 누릅니다.
2. 클로드에게 **"패드뷰 켜줘"**라고 하세요. QuickTime Player 창이 열립니다.
3. 창의 녹화 버튼 옆 **작은 화살표**를 누르고 **카메라**에서 iPad를 고르세요. 녹화 버튼은 누르지 않아도 됩니다.
4. iPad에 쓰고 **"필기 확인해 봐"**라고 물어보세요.

이렇게도 물어볼 수 있어요.

- "정답은 말하지 말고, 처음 틀린 줄만 찾아줘."
- "가운데에 4x를 추가했어. 이제 맞아?"
- "다음 단계로 갈 힌트 하나만 줘."

끝나면 **"패드뷰 꺼줘"**라고 하고 QuickTime 창을 닫으세요.

## 처음에 나오는 허용 창

- **화면 기록:** 클로드가 QuickTime 창을 찍을 때 필요해요. **시스템 설정 > 개인정보 보호 및 보안 > 화면 및 시스템 오디오 녹음**에서 지금 쓰는 앱(터미널 또는 Claude)을 켜고, 그 앱을 다시 여세요.
- **카메라:** QuickTime Player가 iPad 화면을 받을 때 필요해요.
- **QuickTime Player 제어:** 창을 대신 열어 주려고 묻습니다. 거절해도 직접 **파일 > 새로운 동영상 녹화**를 누르면 됩니다.

## 안 될 때

- **내 얼굴이 보여요:** 맥 카메라가 선택된 상태예요. 화살표를 눌러 iPad로 바꾸세요.
- **카메라 목록에 iPad가 없어요:** iPad 잠금을 풀고 케이블을 다시 꽂으세요. 그래도 없으면 데이터 전송이 되는 케이블로 바꿔 보세요.
- **"패드뷰 켜줘"를 못 알아들어요:** Claude Code에서 `/padview 켜줘`라고 입력하세요.
- **글씨를 잘못 읽어요:** iPad에서 그 부분을 확대하고 다시 물어보세요.
- **무선으로 쓰고 싶어요:** 맥의 AirPlay로 받으면 iPad 화면이 맥 화면 전체를 덮어서 클로드에게 말을 걸기 어려워요. 그래서 케이블을 씁니다.

## 내 화면은 어디로 가나요?

- "확인해 봐"라고 할 때만 QuickTime 창 하나를 찍습니다. 맥 화면 전체는 찍지 않아요.
- 찍은 그림은 클로드가 읽도록 Anthropic으로 보내집니다. 알림이나 비밀번호가 보이지 않게 해 주세요.
- 맥에는 마지막 한 장만 `~/.cache/padview`에 남고, "패드뷰 꺼줘"라고 하면 지웁니다.

## 윈도우에서 쓰기

원작의 무선 수신기를 그대로 쓰고, 클로드용 설명만 더했습니다. PowerShell에 붙여 넣으세요.

```powershell
git clone https://github.com/KANGSIK-SEO/macpadview.git $HOME\macpadview
New-Item -ItemType Directory -Force $HOME\.claude\skills | Out-Null
Copy-Item -Recurse -Force $HOME\macpadview\.claude\skills\padview $HOME\.claude\skills\
```

"패드뷰 켜줘"라고 하면 원작자의 수신기를 내려받아 실행합니다. 그다음 iPad의 **제어 센터 > 화면 미러링 > PadView**를 고르세요. 이 수신기는 코드 서명이 없는 시험판이라, 믿을 수 있는 집 와이파이에서만 쓰는 게 좋아요. 자세한 내용은 [원작 설명서](README.windows-chatgpt.md)에 있습니다. 윈도우에서도 실제로 돌려 보지는 못했습니다.

## 만든 사람과 라이선스

- 원작: [PadView](https://github.com/1st0Groom/PadView), 1st0Groom. 원작은 [AirScreen](https://github.com/donerfolk/airscreen)과 [UxPlay](https://github.com/FDH2/UxPlay)를 바탕으로 합니다.
- 이 버전에서 바꾼 것: [CHANGES.md](CHANGES.md)
- 라이선스: 원작과 같은 [GPL-3.0](LICENSE). 보증은 없습니다.

Apple, Anthropic, OpenAI의 공식 제품이 아닙니다.
