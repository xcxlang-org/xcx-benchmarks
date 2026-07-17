import times, strutils

var counter = 0
let t0 = cpuTime()
for a in 0..<1000:
  for b in 0..<1000:
    for c in 1..1000:
      inc(counter)
      if c mod 500 == 0: break
let t1 = cpuTime()
echo "[07] For Break: " & $(((t1 - t0) * 1000).formatFloat(ffDecimal, 2)) & " ms (c=" & $counter & ")"