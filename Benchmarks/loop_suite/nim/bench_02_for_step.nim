import times, strutils

var counter = 0
let t0 = cpuTime()
var i = 0
while i <= 998:
  var j = 0
  while j <= 998:
    var k = 0
    while k <= 998:
      inc(counter)
      inc(k, 2)
    inc(j, 2)
  inc(i, 2)
let t1 = cpuTime()
echo "[02] For Step: " & $(((t1 - t0) * 1000).formatFloat(ffDecimal, 2)) & " ms (c=" & $counter & ")"