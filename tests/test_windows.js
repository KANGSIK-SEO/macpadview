// windows.js의 고르는 규칙을 맥 없이 확인한다: node tests/test_windows.js
const assert = require('assert'), fs = require('fs'), path = require('path')
const src = fs.readFileSync(path.join(__dirname, '../.claude/skills/padview/scripts/windows.js'), 'utf8')

function run({ pids = [77], windows, opaque, broken }) {
  const ref = { opaque }
  const ObjC = {
    import() {},
    unwrap: x => x,
    deepUnwrap: x => {
      if (broken) return undefined
      if (x === ref) { if (opaque) return undefined; return windows }
      return x === 'cast' ? windows : undefined
    },
    castRefToObject: x => { if (x === ref && !opaque) throw new Error('Ref has no type'); return 'cast' }
  }
  const $ = {
    NSRunningApplication: { runningApplicationsWithBundleIdentifier: id => {
      assert.equal(id, 'com.erniu.imirror'); return pids.map(p => ({ processIdentifier: p })) } },
    CGWindowListCopyWindowInfo: (o, n) => { assert.deepEqual([o, n], [17, 0]); return ref }
  }
  return new Function('ObjC', '$', src + '\nreturn run()')(ObjC, $)
}
const w = (n, name, layer = 3, W = 900, H = 700, pid = 77) => ({ kCGWindowNumber: n, kCGWindowOwnerPID: pid, kCGWindowLayer: layer, kCGWindowName: name, kCGWindowBounds: { X: 0, Y: 0, Width: W, Height: H } })
const ipad = w(3, '내 iPad')

// 다른 앱, 메뉴 막대 아이콘, 연결 암호 창, 안내 창은 고르지 않는다
const windows = [w(1, 'x', 0, 900, 700, 50), w(2, '', 25, 30, 30), w(4, 'iMirror Code', 3, 360, 208), w(5, 'Welcome to iMirror', 0), ipad]
for (const opaque of [false, true]) assert.equal(run({ windows, opaque }), '3')
// 연결 암호 창만 떠 있으면 찍을 창이 없다
assert.equal(run({ windows: windows.slice(0, 4) }), '')
assert.equal(run({ windows: [w(4, 'iMirror 验证码', 3, 360, 208), w(6, 'General', 0)] }), '')
// "항상 위"를 끈 창도 찾는다
assert.equal(run({ windows: [w(5, 'Welcome to iMirror', 0), w(8, '내 iPad', 0)] }), '8')
// 여러 기기면 앞의 창부터
assert.equal(run({ windows: [w(9, 'iPhone'), ipad] }), '9\n3')
// 제목을 못 읽는 상태(화면 기록 허용 전)
assert.equal(run({ windows: [w(7, undefined)] }), '7')
assert.equal(run({ pids: [], windows }), '')
assert.throws(() => run({ windows, opaque: true, broken: true }))
console.log('windows.js ok')
