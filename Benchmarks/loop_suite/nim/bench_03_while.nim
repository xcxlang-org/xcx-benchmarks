import times, strutils

var counter = 0
var a = 0
let t0 = cpuTime()
while a < 1000:
  var b = 0
  while b < 1000:
    var c = 0
    while c < 1000:
      inc(counter)
      inc(c)
    inc(b)
  inc(a)
let t1 = cpuTime()
echo "[03] While Up: " & $(((t1 - t0) * 1000).formatFloat(ffDecimal, 2)) & " ms (c=" & $counter & ")"