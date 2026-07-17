import time

counter = 0
a = 0
t0 = time.perf_counter()

while a < 1000:
    b = 0
    while b < 1000:
        c = 0
        while c < 1000:
            counter += 1
            c += 1
        b += 1
    a += 1

t1 = time.perf_counter()
print(f"[03] While Up: {(t1 - t0) * 1000:.2f} ms")