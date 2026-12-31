// windows.js의 고르는 규칙을 맥 없이 확인한다: node tests/test_windows.js
const assert = require('assert'), fs = require('fs'), path = require('path')
const src = fs.readFileSync(path.join(__dirname, '../.claude/skills/padview/scripts/windows.js'), 'utf8')

function run({ pids, windows, opaque, broken }) {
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
      assert.equal(id, 'com.apple.QuickTimePlayerX'); return pids.map(p => ({ processIdentifier: p })) } },
    CGWindowListCopyWindowInfo: (o, n) => { assert.deepEqual([o, n], [17, 0]); return ref }
  }
  return new Function('ObjC', '$', src + '\nreturn run()')(ObjC, $)
}
const w = (n, pid, W = 900, H = 700, layer = 0) => ({ kCGWindowNumber: n, kCGWindowOwnerPID: pid, kCGWindowLayer: layer, kCGWindowBounds: { X: 0, Y: 0, Width: W, Height: H } })
const windows = [w(1, 50), w(2, 77, 300, 60), w(3, 77), w(4, 77, 900, 700, 25), w(5, 77)]

for (const opaque of [false, true]) assert.equal(run({ pids: [77], windows, opaque }), '3\n5')
assert.equal(run({ pids: [], windows }), '')
assert.equal(run({ pids: [99], windows }), '')
assert.throws(() => run({ pids: [77], windows, opaque: true, broken: true }))
console.log('windows.js ok')
