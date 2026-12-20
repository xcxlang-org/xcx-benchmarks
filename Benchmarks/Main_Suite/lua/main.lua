local os_clock = os.clock

-- --- 1. FIB(30) ---
local function fib(n)
    if n <= 1 then return n end
    return fib(n - 1) + fib(n - 2)
end

local t0 = os_clock()
local res_fib = fib(30)
local t1 = os_clock()
print(string.format("fib(30): %.2f ms (result=%d)", (t1 - t0) * 1000, res_fib))

-- --- 2. LCG(100M) ---
local state = 1
local sink = 0
local iters = 100000000
local t2 = os_clock()
for i = 1, iters do
    state = (state * 1103515245 + 12345) % 2147483648
    sink = (sink + state) % 2147483648
end
local t3 = os_clock()
print(string.format("lcg(100m): %.2f ms (result=%d, sink=%d)", (t3 - t2) * 1000, state, sink))

-- --- 3. SIEVE(10M) ---
local limit = 10000000
-- Inicjalizacja tablicy
local sieve = {}
for i = 0, limit do sieve[i] = true end

local t4 = os_clock()
for i = 2, math.floor(math.sqrt(limit)) do
    if sieve[i] then
        for j = i * i, limit, i do
            sieve[j] = false
        end
    end
end
local prime_count = 0
for i = 2, limit do
    if sieve[i] then prime_count = prime_count + 1 end
end
local t5 = os_clock()
print(string.format("sieve: %.2f ms (primes=%d)", (t5 - t4) * 1000, prime_count))

-- --- 4. JSON (NO IN STDLIB ---
print("json: N/A (Stdlib Penalty Applied)")
