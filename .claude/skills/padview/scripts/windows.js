// macOS에 떠 있는 QuickTime Player 창의 번호를 한 줄에 하나씩, 앞에 있는 창부터 출력한다.
// 실행: osascript -l JavaScript windows.js
// 화면을 찍지 않고 창 목록만 읽는다.
ObjC.import('AppKit')
ObjC.import('CoreGraphics')

const APP = 'com.apple.QuickTimePlayerX'
const MIN_SIZE = 200 // 조절 막대나 작은 알림 창은 건너뛴다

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
  return toArray($.CGWindowListCopyWindowInfo(1 | 16, 0))
    .filter(w => pids.includes(w.kCGWindowOwnerPID) && w.kCGWindowLayer === 0)
    .filter(w => w.kCGWindowBounds.Width >= MIN_SIZE && w.kCGWindowBounds.Height >= MIN_SIZE)
    .map(w => w.kCGWindowNumber)
    .join('\n')
}
