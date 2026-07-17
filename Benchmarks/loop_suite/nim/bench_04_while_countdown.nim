import times, strutils

var counter = 0
var a = 1000
let t0 = cpuTime()
while a > 0:
  var b = 1000
  while b > 0:
    var c = 1000
    while c > 0:
      inc(counter)
      dec(c)
    dec(b)
  dec(a)
let t1 = cpuTime()
echo "[04] While Down: " & $(((t1 - t0) * 1000).formatFloat(ffDecimal, 2)) & " ms (c=" & $counter & ")"