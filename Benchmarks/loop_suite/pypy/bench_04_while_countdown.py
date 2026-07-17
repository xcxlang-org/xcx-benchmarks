import time

counter = 0
a = 1000
t0 = time.perf_counter()

while a > 0:
    b = 1000
    while b > 0:
        c = 1000
        while c > 0:
            counter += 1
            c -= 1
        b -= 1
    a -= 1

t1 = time.perf_counter()
print(f"[04] While Down: {(t1 - t0) * 1000:.2f} ms")