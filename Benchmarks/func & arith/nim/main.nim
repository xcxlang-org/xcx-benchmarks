

import times, strformat

type Pair = object
  a: int64
  b: int64

proc add(a: int64, b: int64): int64 =
  (a + b) mod 4294967296

proc mul(x: int64, y: int64): int64 =
  (add(x, y) * 2) mod 4294967296

when isMainModule:
  let n = 1_000_000
  var acc: int64 = 0

  # --- 1. CROSS_FUNC 1M ---
  let t0 = cpuTime()
  for _ in 0..<n:
    acc = (mul(acc, 1)) mod 4294967296
  let t1 = cpuTime()
  var printAcc = if acc >= 2147483648: acc - 4294967296 else: acc
  echo fmt"cross_func 1M: {(t1 - t0) * 1000:.0f} ms (acc={printAcc})"

  # --- 2. INLINE_ARITH 1M ---
  var acc2: int64 = 0
  let t2 = cpuTime()
  for _ in 0..<n:
    acc2 = ((acc2 + 1) * 2) mod 4294967296
  let t3 = cpuTime()
  var printAcc2 = if acc2 >= 2147483648: acc2 - 4294967296 else: acc2
  echo fmt"inline_arith 1M: {(t3 - t2) * 1000:.0f} ms (acc2={printAcc2})"

  # --- 3. ARRAY ALLOC & TRAVERSE 1M ---
  let t4 = cpuTime()
  var arr = newSeq[Pair](n)
  for i in 0..<n:
    arr[i] = Pair(a: int64(i), b: int64(i) * 2)
  var total: int64 = 0
  for p in arr:
    total += p.a + p.b
  let t5 = cpuTime()
  echo fmt"array_alloc_1m: {(t5 - t4) * 1000:.0f} ms (sum={total})"