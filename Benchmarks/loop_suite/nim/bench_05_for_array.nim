import times, strutils

let items = @[1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
var counter = 0
let t0 = cpuTime()
for x in 0..<100000:
  for el in items:
    counter += el
let t1 = cpuTime()
echo "[05] For Array: " & $(((t1 - t0) * 1000).formatFloat(ffDecimal, 2)) & " ms (c=" & $counter & ")"