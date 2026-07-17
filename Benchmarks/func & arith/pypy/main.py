import time

def add(a, b):
    return (a + b) % 4294967296

def mul(x, y):
    return (add(x, y) * 2) % 4294967296

# --- 1. CROSS_FUNC 1M ---
n = 1_000_000
acc = 0
t1 = time.perf_counter()
for i in range(n):
    acc = (mul(acc, 1)) % 4294967296
cross_elapsed = (time.perf_counter() - t1) * 1000
print_acc = acc - 4294967296 if acc >= 2147483648 else acc
print(f"cross_func 1M: {cross_elapsed:.0f} ms (acc={print_acc})")

# --- 2. INLINE_ARITH 1M ---
acc2 = 0
t2 = time.perf_counter()
for i in range(n):
    acc2 = ((acc2 + 1) * 2) % 4294967296
inline_elapsed = (time.perf_counter() - t2) * 1000
print_acc2 = acc2 - 4294967296 if acc2 >= 2147483648 else acc2
print(f"inline_arith 1M: {inline_elapsed:.0f} ms (acc2={print_acc2})")

# --- 3. ARRAY ALLOC & TRAVERSE 1M ---
t3 = time.perf_counter()
arr = []
for i in range(n):
    arr.append([i, i * 2]) # Allocating small list as struct
total = 0
for item in arr:
    total += item[0] + item[1]
t4 = time.perf_counter()
alloc_elapsed = (t4 - t3) * 1000
print(f"array_alloc_1m: {alloc_elapsed:.0f} ms (sum={total})")