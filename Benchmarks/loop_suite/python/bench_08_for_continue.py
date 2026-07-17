import time

counter = 0
t0 = time.perf_counter()

for a in range(1, 1001):
    for b in range(1, 1001):
        for c in range(1, 1001):
            if c % 2 == 0:
                continue
            counter += 1

t1 = time.perf_counter()
print(f"[08] For Continue: {(t1 - t0) * 1000:.2f} ms")