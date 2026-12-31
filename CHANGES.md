# 원작에서 바꾼 것

이 저장소는 [1st0Groom/PadView](https://github.com/1st0Groom/PadView)의 `aa1e088`(2026-12-31)을 2026-12-31에 고친 버전입니다. 라이선스는 원작과 같은 GPL-3.0이고, 원작의 커밋 기록을 그대로 남겼습니다.

## 더한 것

- `.claude/skills/padview/SKILL.md`: Claude Code용 설명. 맥과 윈도우를 함께 다룹니다.
- `.claude/skills/padview/scripts/pad.sh`: 맥에서 QuickTime Player 창을 열고 그 창만 찍습니다.
- `.claude/skills/padview/scripts/windows.js`: 찍을 창의 번호를 찾습니다.
- `.claude/skills/padview/scripts/launch.ps1`: 원작 `skills/padview/scripts/launch.ps1`의 사본. 내용은 같습니다.
- `tests/`: 맥 없이 돌리는 시험.
- `README.md`(새로 씀), `CHANGES.md`

## 바꾼 것

- 원작 `README.md`를 `README.windows-chatgpt.md`로 이름만 바꿨습니다.
- `.gitattributes`에 `*.sh`의 줄바꿈 설정을 한 줄 더했습니다.

나머지 파일(윈도우 수신기, ChatGPT용 스킬, 라이선스 문서)은 원작 그대로입니다.

## 시험 돌리기

```bash
sh tests/test_pad.sh
node tests/test_windows.js
```

맥 명령을 가짜로 바꿔 순서와 결과를 확인합니다. 실제 화면을 찍는 부분은 맥과 iPad가 있어야 확인할 수 있습니다.
