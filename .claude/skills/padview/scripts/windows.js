// 화면에 떠 있는 iPad 미러링 창(iMirror 앱)의 번호를 한 줄에 하나씩, 앞에 있는 창부터 출력한다.
// 실행: osascript -l JavaScript windows.js
// 화면을 찍지 않고 창 목록만 읽는다.
ObjC.import('AppKit')
ObjC.import('CoreGraphics')

const APP = 'com.erniu.imirror'
const MIN_SIZE = 200
const NORMAL = 0
const ON_TOP = 3 // 미러링 창은 기본으로 "항상 위"에 뜬다
// iPad 화면이 아닌 창: 연결 암호, 처음 안내, 설정, 정보
const NOT_MIRROR = /iMirror|^(General|Pairing|About|Settings|通用|配对|关于)$/

function toArray(ref) {
  // macOS 버전에 따라 바로 풀리기도 하고, 형 변환을 거쳐야 풀리기도 한다.
  try {
    const direct = ObjC.deepUnwrap(ref)
    if (Array.isArray(direct)) return direct
  } catch (e) {}
  const cast = ObjC.deepUnwrap(ObjC.castRefToObject(ref))
  if (Array.isArray(cast)) return cast
  throw new Error('window list unavailable')
}

function run() {
  const apps = $.NSRunningApplication.runningApplicationsWithBundleIdentifier(APP)
  const pids = ObjC.unwrap(apps).map(a => a.processIdentifier)
  if (!pids.length) return ''
  // 1 = 지금 화면에 보이는 창만, 16 = 바탕화면 요소 제외
  const windows = toArray($.CGWindowListCopyWindowInfo(1 | 16, 0))
    .filter(w => pids.includes(w.kCGWindowOwnerPID))
    .filter(w => w.kCGWindowBounds.Width >= MIN_SIZE && w.kCGWindowBounds.Height >= MIN_SIZE)
    // 창 제목은 화면 기록이 허용돼야 읽힌다. 못 읽으면 남겨 두고, 찍는 단계에서 막히게 둔다.
    .filter(w => w.kCGWindowName === undefined || !NOT_MIRROR.test(w.kCGWindowName))
  const onTop = windows.filter(w => w.kCGWindowLayer === ON_TOP)
  const found = onTop.length ? onTop : windows.filter(w => w.kCGWindowLayer === NORMAL)
  return found.map(w => w.kCGWindowNumber).join('\n')
}
