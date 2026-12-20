import time

s = ""
t0 = time.perf_counter()

for i in range(100000):
    s += "a"

t1 = time.perf_counter()
print(f"[10] Str Concat 100k: {(t1 - t0) * 1000:.2f} ms (len={len(s)})")