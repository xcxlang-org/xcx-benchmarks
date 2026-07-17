import times, strutils

var counter = 0
let t0 = cpuTime()
for a in 0..<1000:
  for b in 0..<1000:
    for c in 0..<1000:
      inc(counter)
let t1 = cpuTime()
echo "[01] Triple For: " & $(((t1 - t0) * 1000).formatFloat(ffDecimal, 2)) & " ms (c=" & $counter & ")"