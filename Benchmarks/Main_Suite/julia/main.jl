using Printf

function fib(n::Int)::Int
    if n <= 1
        return n
    end
    return fib(n-1) + fib(n-2)
end

function run_lcg(iters::Int64, state_in::Int64)
    state = state_in
    sink = Int64(0)
    for _ in 1:iters
        state = (state * 1103515245 + 12345) % 2147483648
        sink = (sink + state) % 2147483648
    end
    return state, sink
end

global_state = Int64(1)
global_iters = Int64(100000000)

function main()
    # --- 1. FIB(30) ---
    t0 = time_ns()
    res_fib = fib(30)
    t1 = time_ns()
    fib_ms = (t1 - t0) / 1_000_000.0
    @printf("fib(30): %.2f ms (result=%d)\n", fib_ms, res_fib)

    # --- 2. LCG(100M) ---
    t2 = time_ns()
    state, sink = run_lcg(global_iters, global_state)
    t3 = time_ns()
    lcg_ms = (t3 - t2) / 1_000_000.0
    @printf("lcg(100m): %.2f ms (result=%d, sink=%d)\n", lcg_ms, state, sink)

    # --- 3. SIEVE(10M) ---
    limit = 10000000
    sieve_arr = trues(limit)
    sieve_arr[1] = false
    t4_val = time_ns()
    for i in 2:Int(floor(sqrt(limit)))
        if sieve_arr[i]
            for j in (i*i):i:limit
                sieve_arr[j] = false
            end
        end
    end
    prime_count = count(sieve_arr)
    t5_val = time_ns()
    sieve_ms = (t5_val - t4_val) / 1_000_000.0
    @printf("sieve: %.2f ms (primes=%d)\n", sieve_ms, prime_count)

    # --- 4. JSON (NO STDLIB) ---
    println("json: N/A (Stdlib Penalty Applied)")
end

main()
