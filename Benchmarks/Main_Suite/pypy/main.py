import time
import json
import sys

# --- 1. FIB(30) ---
def fib(n):
    if n <= 1: return n
    return fib(n - 1) + fib(n - 2)

t0 = time.perf_counter()
res_fib = fib(30)
t1 = time.perf_counter()
print(f"fib(30): {(t1 - t0) * 1000:.2f} ms (result={res_fib})")

# --- 2. LCG(100M) ---
state = 1
sink = 0
iters = 100_000_000
t2 = time.perf_counter()
for _ in range(iters):
    state = (state * 1103515245 + 12345) % 2147483648
    sink = (sink + state) % 2147483648
t3 = time.perf_counter()
print(f"lcg(100m): {(t3 - t2) * 1000:.2f} ms (result={state}, sink={sink})")

# --- 3. SIEVE(10M) ---
limit = 10_000_000
sieve = [True] * (limit + 1)
sieve[0] = sieve[1] = False
t4 = time.perf_counter()
for i in range(2, int(limit**0.5) + 1):
    if sieve[i]:
        for j in range(i*i, limit + 1, i):
            sieve[j] = False
prime_count = sum(sieve)
t5 = time.perf_counter()
print(f"sieve: {(t5 - t4) * 1000:.2f} ms (primes={prime_count})")

# --- 4. JSON (Stdlib) ---
json_payload = json.dumps([{"id": i, "name": f"User_{i}", "active": True, "tags": ["a", "b"]} for i in range(1000)])

t6 = time.perf_counter()
data = json.loads(json_payload)
extracted_name = data[499]["name"]
t7 = time.perf_counter()
print(f"json: {(t7 - t6) * 1000:.2f} ms (extracted={extracted_name})")
