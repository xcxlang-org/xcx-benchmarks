import times, strutils

var acc = 0.0
let t0 = cpuTime()
for a in 1..1000:
  for b in 1..1000:
    acc += (float(a * b) / 1000.0)
let t1 = cpuTime()
echo "[09] Float Arith: " & $(((t1 - t0) * 1000).formatFloat(ffDecimal, 2)) & " ms (acc=" & $acc & ")"