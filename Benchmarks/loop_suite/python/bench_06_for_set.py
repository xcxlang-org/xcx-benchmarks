import time

pool = set(range(1, 11))
counter = 0
t0 = time.perf_counter()

for x in range(100000):
    for el in pool:
        counter += el

t1 = time.perf_counter()
print(f"[06] For Set: {(t1 - t0) * 1000:.2f} ms")