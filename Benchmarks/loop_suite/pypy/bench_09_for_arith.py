import time

acc = 0.0
t0 = time.perf_counter()

for a in range(1, 1001):
    for b in range(1, 1001):
        acc += (a * b) / 1000.0

t1 = time.perf_counter()
print(f"[09] Float Arith: {(t1 - t0) * 1000:.2f} ms")