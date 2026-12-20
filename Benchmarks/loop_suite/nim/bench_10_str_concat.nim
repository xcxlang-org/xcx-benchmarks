import std/monotimes, strutils, os, times

var s = ""
let t0 = getMonoTime()
for i in 0..<100000:
  s = s & "a"
let t1 = getMonoTime()
let ms = float((t1 - t0).inMicroseconds()) / 1000.0
echo "[10] Str Concat 100k: " & ms.formatFloat(ffDecimal, 2) & " ms (len=" & $s.len & ")"