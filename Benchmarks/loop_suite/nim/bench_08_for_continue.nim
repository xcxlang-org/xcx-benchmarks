import times, strutils

var counter = 0
let t0 = cpuTime()
for a in 0..<1000:
  for b in 0..<1000:
    for c in 1..1000:
      if c mod 2 == 0: continue
      inc(counter)
let t1 = cpuTime()
echo "[08] For Continue: " & $(((t1 - t0) * 1000).formatFloat(ffDecimal, 2)) & " ms (c=" & $counter & ")"