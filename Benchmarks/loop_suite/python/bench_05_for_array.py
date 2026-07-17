import time

items = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
counter = 0
t0 = time.perf_counter()

for x in range(100000):
    for el in items:
        counter += el

t1 = time.perf_counter()
print(f"[05] For Array: {(t1 - t0) * 1000:.2f} ms")