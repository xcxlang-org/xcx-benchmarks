import times
import std/strformat
import std/json

proc fib(n: int): int =
  if n <= 1: return n
  return fib(n - 1) + fib(n - 2)

when isMainModule:
  # --- 1. FIB(30) ---
  let t0 = cpuTime()
  let resFib = fib(30)
  let t1 = cpuTime()
  echo fmt"fib(30): {(t1 - t0) * 1000:.2f} ms (result={resFib})"

  # --- 2. LCG(100M) ---
  var state: int64 = 1
  var sink: int64 = 0
  let iters = 100_000_000
  let t2 = cpuTime()
  for _ in 0..<iters:
    state = (state * 1103515245 + 12345) mod 2147483648
    sink = (sink + state) mod 2147483648
  let t3 = cpuTime()
  echo fmt"lcg(100m): {(t3 - t2) * 1000:.2f} ms (result={state}, sink={sink})"

  # --- 3. SIEVE(10M) ---
  let limit = 10_000_000
  var sieve = newSeq[bool](limit + 1)
  for i in 0..limit: sieve[i] = true
  sieve[0] = false
  sieve[1] = false

  let t4 = cpuTime()
  var i = 2
  while i * i <= limit:
    if sieve[i]:
      var j = i * i
      while j <= limit:
        sieve[j] = false
        j += i
    inc i
  var primeCount = 0
  for i in 2..limit:
    if sieve[i]: inc primeCount
  let t5 = cpuTime()
  echo fmt"sieve: {(t5 - t4) * 1000:.2f} ms (primes={primeCount})"

  # --- 4. JSON (STDLIB) ---
  var users = newJArray()
  for i in 0..<1000:
    users.add(%*{"id": i, "name": "User_" & $i, "active": true, "tags": ["a", "b"]})
  let payload = $users

  let t6 = cpuTime()
  let data = parseJson(payload)
  let extracted = data[499]["name"].getStr()
  let t7 = cpuTime()
  echo fmt"json: {(t7 - t6) * 1000:.2f} ms (extracted={extracted})"
