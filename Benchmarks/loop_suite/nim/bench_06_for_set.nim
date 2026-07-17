import times, sets, strutils

var pool = initHashSet[int]()
for i in 1..10: pool.incl(i)

var counter = 0
let t0 = cpuTime()
for x in 0..<100000:
  for el in pool:
    counter += el
let t1 = cpuTime()
echo "[06] For Set: " & $(((t1 - t0) * 1000).formatFloat(ffDecimal, 2)) & " ms (c=" & $counter & ")"