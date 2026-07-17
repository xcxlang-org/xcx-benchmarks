import time

counter = 0
t0 = time.perf_counter()

for a in range(0, 999, 2):
    for b in range(0, 999, 2):
        for c in range(0, 999, 2):
            counter += 1

t1 = time.perf_counter()
print(f"[02] For Step: {(t1 - t0) * 1000:.2f} ms")