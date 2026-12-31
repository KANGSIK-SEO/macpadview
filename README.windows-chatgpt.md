<div align="center">

# PadView

**iPad에 쓰고, ChatGPT에 바로 물어보세요.**

[시작하기](#시작하기)　·　[활용 예시](#이렇게-활용해-보세요)　·　[스킬 열기](https://github.com/1st0Groom/PadView/tree/main/skills/padview)

</div>

![왼쪽 ChatGPT의 기댓값 문제와 오른쪽 PadView에 보이는 iPad 계산기와 Goodnotes 손풀이](docs/padview-study.png)

*왼쪽은 ChatGPT가 낸 기댓값 문제, 오른쪽은 PadView로 띄운 iPad 계산기와 Goodnotes 풀이입니다.*

**“기댓값이 1,550원으로 나왔어. 내가 확률을 제대로 곱했는지 봐줘.”**

**PadView**는 iPad 화면을 Windows PC의 ChatGPT Work 대화 옆에 실시간으로 띄워 줍니다. 왼쪽에서 받은 문제를 오른쪽 Goodnotes에서 풀고, 그대로 질문하세요. ChatGPT가 요청한 시점의 화면을 보고 답합니다.

답변을 읽고, iPad에서 한 줄을 고치고, **“이제 맞아?”**라고 이어서 물어보세요. 새 이미지를 준비할 필요가 없습니다.

## 이런 분께 추천해요

- **손으로 풀어야 이해가 잘되는 분**　수식이나 도형을 키보드로 옮기지 않고, 막힌 부분에서 힌트를 받을 수 있어요.
- **PDF에 밑줄을 그으며 읽는 분**　문단과 그래프를 한 화면에 놓고, 두 내용이 어떻게 연결되는지 물어볼 수 있어요.
- **그려 가며 생각하는 분**　스케치나 설계도에 직접 화살표를 그려 질문할 위치를 짚을 수 있어요.

## 이렇게 활용해 보세요

### ✍️ 풀이를 고치면서 한 단계씩 확인하기

Goodnotes에 문제와 풀이를 함께 띄워 두세요. 먼저 힌트만 받고, 직접 고친 다음 다시 확인하면 풀이의 어느 단계에서 실수했는지 짚기 좋습니다.

> **나**　정답은 말하지 말고, 처음 틀린 줄만 찾아줘.
>
> **ChatGPT**　두 번째 줄을 볼까요? (x + 2)²을 (x + 2)(x + 2)로 풀어 쓰면 어떤 항들이 생기나요?
>
> *iPad에서 식을 다시 전개합니다.*
>
> **나**　가운데에 4x를 추가했어. 이번엔 맞아?

### 📖 논문의 그림과 본문을 함께 읽기

논문의 그래프와 설명 문단이 함께 보이도록 확대하고, 궁금한 구간에 동그라미를 그려 보세요.

> “동그라미 친 구간에서 파란 선과 회색 선이 벌어져. 아래 문단에서 이 차이를 어떻게 설명하는지 찾아줘. 화면만으로 알 수 없는 부분은 구분해 줘.”

### 🎨 스케치 두 개를 나란히 비교하기

그림 앱에서 시안을 나란히 놓고 비교 기준을 정해 주세요. 수정한 뒤 같은 기준으로 다시 물어볼 수 있습니다.

> “왼쪽과 오른쪽 중 제목이 먼저 눈에 들어오는 쪽은 어디야? 글자 크기와 주변 여백을 기준으로 설명해 줘.”

### 📐 설계도와 손그림으로 위치 설명하기

도면에 이동 경로를 그리거나 부품에 번호를 붙이면 긴 설명 없이 같은 위치를 가리킬 수 있습니다.

> “1번 입구에서 2번 책상까지 빨간 선을 따라가면 어디가 가장 좁아 보여? 실제 폭을 확인하려면 어떤 치수를 봐야 해?”

> [!TIP]
> **보고 싶은 부분을 크게, 질문은 구체적으로.** 작은 글씨는 iPad에서 확대하고, 필요한 조건이나 범례도 함께 보여 주세요. PadView는 현재 미러링된 화면만 보여 줍니다. 화면 밖의 페이지를 보려면 해당 부분으로 이동한 뒤 다시 물어보세요.

## 시작하기

Windows PC에서 아래 내용을 복사해 **ChatGPT Work**에 보내세요.

```text
https://github.com/1st0Groom/PadView/tree/main/skills/padview

이거 설치하고 실행해줘. 사용법도 알려줘.
```

처음 한 번은 ChatGPT가 PadView를 설치하고 실행합니다. 오른쪽에 화면이 자동으로 열리지 않으면 실행 후 PC에서 [PadView 화면 열기](http://127.0.0.1:18792/)를 누르세요.

PC와 iPad를 같은 공유기에 연결하고, iPad에서 **제어 센터 → 화면 미러링 → PadView**를 선택하세요. 암호를 물어보면 PC에 뜬 네 자리 숫자를 입력하면 돼요.

화면이 보이면 **“필기 확인해 봐”**라고 물어보세요. 다음부터는 **“패드뷰 켜줘”**라고 한 뒤 iPad에서 미러링만 다시 연결하면 됩니다.

<details>
<summary>사용 환경</summary>

Windows 10/11 x64 PC와 iPad를 같은 공유기에 연결하세요. PC에서는 로컬 스킬과 명령 실행, 내장 브라우저를 지원하는 ChatGPT Work가 필요합니다. iPad에 따로 설치할 앱은 없습니다.

</details>

## 자주 묻는 질문

<details>
<summary><strong>화면이 계속 보이면 ChatGPT도 계속 읽고 있나요?</strong></summary>

PadView는 iPad에서 받은 화면을 PC에 실시간으로 보여 줍니다. 스킬은 사용자가 확인을 요청할 때 현재 화면을 한 번 읽습니다. PadView 자체는 영상을 녹화하거나 Drive에 올리지 않습니다. ChatGPT에 보여 준 화면은 AI 분석에 사용되므로 민감한 자료나 알림은 미리 숨겨 주세요.

</details>

<details>
<summary><strong>Goodnotes 옆에 띄운 계산기가 PC에서는 안 보여요.</strong></summary>

Goodnotes의 **공유 및 내보내기 → 프레젠테이션 옵션**에서 보이는 범위를 바꿀 수 있습니다. 풀이만 보여 주려면 페이지 미러링을, 계산기까지 같이 보여 주려면 **전체 화면 미러링**을 선택하세요. [Goodnotes 공식 안내](https://support.goodnotes.com/hc/ko-kr/articles/7353727934223)

</details>

<details>
<summary><strong>별도 앱이나 API 키가 필요한가요?</strong></summary>

iPad에는 별도 앱을 설치할 필요가 없습니다. Windows에서는 첫 실행 때 스킬이 이 저장소의 수신기를 내려받아 파일을 검증하고 백그라운드에서 실행합니다. Python이나 FFmpeg를 따로 설치할 필요가 없고, 별도 OpenAI API 키도 사용하지 않습니다. ChatGPT의 이용 조건과 사용 한도는 그대로 적용됩니다.

</details>

<details>
<summary><strong>스킬이 안 보이거나 연결이 안 되면 어떻게 하나요?</strong></summary>

- 새 대화에서 **$padview 패드뷰 켜줘**라고 요청하세요. Windows 실행 또는 방화벽 승인이 필요할 수 있습니다.
- iPad 목록에 PadView가 없으면 PC와 같은 공유기에 연결됐는지 확인하세요. 게스트 Wi-Fi에서는 기기 검색이 제한될 수 있습니다.
- [Windows용 ZIP](https://github.com/1st0Groom/PadView/releases/tag/v0.1.0)을 직접 받아 압축을 풀고 **Setup-Skill.cmd**를 실행하는 방법도 있습니다. 스킬 없이 보려면 **PadView.exe**를 실행하고 PC에서 [로컬 화면](http://127.0.0.1:18792/)을 여세요.

</details>

<details>
<summary><strong>화면을 돌리거나 공유를 끝내고 싶어요.</strong></summary>

PC 영상 위에서 마우스를 움직이면 회전과 종료 버튼이 나타납니다. iPad 제어 센터에서 **미러링 중단**을 선택하면 화면 공유가 끝납니다. PC 수신기까지 닫으려면 **수신기 종료**를 누르세요. 탭만 닫으면 수신기는 계속 실행됩니다.

</details>

---

**사용 전 참고**　현재 Windows 버전은 코드 서명 전 테스트 빌드입니다. 신뢰하는 개인 네트워크에서만 사용하세요. 웹 화면은 PC 로컬 주소에서 열리며 같은 PC의 다른 프로그램도 접근할 수 있습니다.

[스킬](skills/padview) · [다운로드](https://github.com/1st0Groom/PadView/releases) · [문제 제보](https://github.com/1st0Groom/PadView/issues) · [빌드 안내](portable/BUILD.md) · [라이선스](LICENSE) · [제3자 고지](licenses/)

PadView는 [AirScreen](https://github.com/donerfolk/airscreen)의 UxPlay 기반 수신 코드를 활용한 독립 프로젝트입니다. Apple 또는 OpenAI의 공식 제품이 아닙니다.
