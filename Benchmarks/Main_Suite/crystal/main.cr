require "json"

def fib(n : Int32) : Int32
  return n if n <= 1
  fib(n - 1) + fib(n - 2)
end

limit = 10_000_000
sieve = Array(Bool).new(limit + 1, true)
sieve[0] = false
sieve[1] = false

# --- 1. FIB(30) ---
t0 = Time.monotonic
res_fib = fib(30)
t1 = Time.monotonic
puts "fib(30): #{(t1 - t0).total_milliseconds.round(2)} ms (result=#{res_fib})"

# --- 2. LCG(100M) ---
state = 1_i64
sink = 0_i64
iters = 100_000_000
t2 = Time.monotonic
iters.times do
  state = (state * 1103515245_i64 + 12345_i64) % 2147483648_i64
  sink = (sink + state) % 2147483648_i64
end
t3 = Time.monotonic
puts "lcg(100m): #{(t3 - t2).total_milliseconds.round(2)} ms (result=#{state}, sink=#{sink})"

# --- 3. SIEVE(10M) ---
t4 = Time.monotonic
i = 2
while i * i <= limit
  if sieve[i]
    j = i * i
    while j <= limit
      sieve[j] = false
      j += i
    end
  end
  i += 1
end
prime_count = sieve.count(true)
t5 = Time.monotonic
puts "sieve: #{(t5 - t4).total_milliseconds.round(2)} ms (primes=#{prime_count})"

# --- 4. JSON (STDLIB) ---
payload = (0...1000).map { |i| {id: i, name: "User_#{i}", active: true, tags: ["a", "b"]}.to_json }.join(",")
payload = "[#{payload}]"

t6 = Time.monotonic
data = JSON.parse(payload)
extracted = data[499]["name"]
t7 = Time.monotonic
puts "json: #{(t7 - t6).total_milliseconds.round(2)} ms (extracted=#{extracted})"
