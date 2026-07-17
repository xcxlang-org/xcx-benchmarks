struct Pair
  getter a : Int64
  getter b : Int64
  def initialize(@a, @b); end
end

def add(a : Int64, b : Int64) : Int64
  (a + b) % 4294967296
end

def mul(x : Int64, y : Int64) : Int64
  (add(x, y) * 2) % 4294967296
end

n = 1_000_000
acc = 0_i64

# --- 1. CROSS_FUNC 1M ---
t0 = Time.monotonic
n.times { acc = (mul(acc, 1_i64)) % 4294967296_i64 }
t1 = Time.monotonic
print_acc = acc >= 2147483648_i64 ? acc - 4294967296_i64 : acc
puts "cross_func 1M: #{(t1 - t0).total_milliseconds.round} ms (acc=#{print_acc})"

# --- 2. INLINE_ARITH 1M ---
acc2 = 0_i64
t2 = Time.monotonic
n.times { acc2 = ((acc2 + 1_i64) * 2) % 4294967296_i64 }
t3 = Time.monotonic
print_acc2 = acc2 >= 2147483648_i64 ? acc2 - 4294967296_i64 : acc2
puts "inline_arith 1M: #{(t3 - t2).total_milliseconds.round} ms (acc2=#{print_acc2})"

# --- 3. ARRAY ALLOC & TRAVERSE 1M ---
t4 = Time.monotonic
arr = Array(Pair).new(n) { |i| Pair.new(i.to_i64, (i.to_i64 * 2)) }
total = 0_i64
arr.each { |p| total += p.a + p.b }
t5 = Time.monotonic
puts "array_alloc_1m: #{(t5 - t4).total_milliseconds.round} ms (sum=#{total})"