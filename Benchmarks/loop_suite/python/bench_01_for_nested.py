import time

counter = 0
t0 = time.perf_counter()

for a in range(1, 1001):
    for b in range(1, 1001):
        for c in range(1, 1001):
            counter += 1

t1 = time.perf_counter()
print(f"[01] Triple For: {(t1 - t0) * 1000:.2f} ms")