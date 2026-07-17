import time

fn fib(n int) int {
    if n <= 1 { return n }
    return fib(n - 1) + fib(n - 2)
}

fn main() {
    // --- 1. FIB(30) ---
    t0 := time.now()
    res_fib := fib(30)
    t1 := time.now()
    println('fib(30): ${f64((t1 - t0).microseconds()) / 1000.0:.2f} ms (result=$res_fib)')

    // --- 2. LCG(100M) ---
    mut state := i64(1)
    iters := 100_000_000
    t2 := time.now()
    for _ in 0 .. iters {
        state = (state * 1103515245 + 12345) % 2147483648
    }
    t3 := time.now()
    println('lcg(100m): ${f64((t3 - t2).microseconds()) / 1000.0:.2f} ms (result=$state)')

    // --- 3. SIEVE(10M) ---
    limit := 10_000_000
    mut sieve := []bool{len: limit + 1, init: true}
    sieve[0] = false
    sieve[1] = false

    t4 := time.now()
    mut i := 2
    for i * i <= limit {
        if sieve[i] {
            mut j := i * i
            for j <= limit {
                sieve[j] = false
                j += i
            }
        }
        i++
    }
    mut prime_count := 0
    for k in 2 .. limit + 1 {
        if sieve[k] { prime_count++ }
    }
    t5 := time.now()
    println('sieve: ${f64((t5 - t4).microseconds()) / 1000.0:.2f} ms (primes=$prime_count)')

    // --- 4. JSON (NO STDLIB) ---
    println('json: N/A (Stdlib Penalty Applied)')
}
