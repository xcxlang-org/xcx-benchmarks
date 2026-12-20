require 'json'

# --- 1. FIB(30) ---
def fib(n)
  return n if n <= 1
  fib(n - 1) + fib(n - 2)
end

t0 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
res_fib = fib(30)
t1 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
puts "fib(30): #{((t1 - t0) * 1000).round(2)} ms (result=#{res_fib})"

# --- 2. LCG(100M) ---
state = 1
sink = 0
iters = 100_000_000
t2 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
iters.times do
  state = (state * 1103515245 + 12345) % 2147483648
  sink = (sink + state) % 2147483648
end
t3 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
puts "lcg(100m): #{((t3 - t2) * 1000).round(2)} ms (result=#{state}, sink=#{sink})"

# --- 3. SIEVE(10M) ---
limit = 10_000_000
sieve = Array.new(limit + 1, true)
sieve[0] = false
sieve[1] = false

t4 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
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
t5 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
puts "sieve: #{((t5 - t4) * 1000).round(2)} ms (primes=#{prime_count})"

# --- 4. JSON ---
payload_arr = (0...1000).map { |i| {"id" => i, "name" => "User_#{i}", "active" => true, "tags" => ["a", "b"]} }
json_payload = JSON.generate(payload_arr)

t6 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
data = JSON.parse(json_payload)
extracted_name = data[499]["name"]
t7 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
puts "json: #{((t7 - t6) * 1000).round(2)} ms (extracted=#{extracted_name})"
