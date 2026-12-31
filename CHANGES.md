# 원작에서 바꾼 것

이 저장소는 [1st0Groom/PadView](https://github.com/1st0Groom/PadView)의 `aa1e088`(2026-12-31)을 2026-12-31에 고친 버전입니다. 라이선스는 원작과 같은 GPL-3.0이고, 원작의 커밋 기록을 그대로 남겼습니다.

## 더한 것

- `.claude/skills/padview/SKILL.md`: Claude Code용 설명. 맥과 윈도우를 함께 다룹니다.
- `.claude/skills/padview/scripts/pad.sh`: 맥에서 iMirror를 켜고, 무선으로 받은 iPad 창만 찍습니다.
- `.claude/skills/padview/scripts/windows.js`: 찍을 창의 번호를 찾습니다.
- `.claude/skills/padview/scripts/launch.ps1`: 원작 `skills/padview/scripts/launch.ps1`의 사본. 내용은 같습니다.
- `install.sh`: 맥에 iMirror와 스킬을 설치합니다.
- `tests/`: 맥 없이 돌리는 시험.
- `README.md`(새로 씀), `CHANGES.md`

## 바꾼 것

- 원작 `README.md`를 `README.windows-chatgpt.md`로 이름만 바꿨습니다.
- `.gitattributes`에 `*.sh`의 줄바꿈 설정을 한 줄 더했습니다.

나머지 파일(윈도우 수신기, ChatGPT용 스킬, 라이선스 문서)은 원작 그대로입니다.

## 기록

- 2026-12-31: 첫 버전. 케이블로 연결해 QuickTime Player 창을 찍었습니다.
- 2026-12-31: 무선만 쓰도록 바꿨습니다. 맥의 AirPlay는 iPad 화면이 맥 전체를 덮어서, 창으로 받는 [iMirror](https://github.com/erniu96/iMirror) 1.2.1을 씁니다. UxPlay도 살펴봤지만 맥에서는 GStreamer 등 함께 깔 것이 많아 고르지 않았습니다.

## 시험 돌리기

```bash
sh tests/test_pad.sh
sh tests/test_install.sh
node tests/test_windows.js
```

맥 명령을 가짜로 바꿔 순서와 결과를 확인합니다. 실제 화면을 찍는 부분은 맥과 iPad가 있어야 확인할 수 있습니다.
