def add(a, b)
  (a + b) % 4294967296
end

def mul(x, y)
  (add(x, y) * 2) % 4294967296
end

n = 1_000_000

# --- 1. CROSS_FUNC 1M ---
acc = 0
t1 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
n.times { acc = mul(acc, 1) % 4294967296 }
cross_elapsed = (Process.clock_gettime(Process::CLOCK_MONOTONIC) - t1) * 1000
print_acc = acc >= 2147483648 ? acc - 4294967296 : acc
puts "cross_func 1M: #{cross_elapsed.round} ms (acc=#{print_acc})"

# --- 2. INLINE_ARITH 1M ---
acc2 = 0
t2 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
n.times { acc2 = ((acc2 + 1) * 2) % 4294967296 }
inline_elapsed = (Process.clock_gettime(Process::CLOCK_MONOTONIC) - t2) * 1000
print_acc2 = acc2 >= 2147483648 ? acc2 - 4294967296 : acc2
puts "inline_arith 1M: #{inline_elapsed.round} ms (acc2=#{print_acc2})"

# --- 3. ARRAY ALLOC & TRAVERSE 1M ---
t3 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
arr = []
n.times { |i| arr << i; arr << i * 2 }
total = 0
n.times { |i| total += arr[2 * i] + arr[2 * i + 1] }
t4 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
alloc_elapsed = (t4 - t3) * 1000
puts "array_alloc_1m: #{alloc_elapsed.round} ms (sum=#{total})"