use std::time::Instant;

fn fib(n: i32) -> i32 {
    if n <= 1 { return n; }
    fib(n - 1) + fib(n - 2)
}

fn main() {
    // --- 1. FIB(30) ---
    let t0 = Instant::now();
    let res_fib = fib(30);
    let time_fib = t0.elapsed().as_secs_f64() * 1000.0;
    println!("fib(30): {:.2} ms (result={})", time_fib, res_fib);

    // --- 2. LCG(100M) ---
    let mut state: i64 = 1;
    let mut sink: i64 = 0;
    let iters = 100_000_000;
    let t0 = Instant::now();
    for _ in 0..iters {
        state = (state * 1103515245 + 12345) % 2147483648;
        sink = (sink + state) % 2147483648;
    }
    let time_lcg = t0.elapsed().as_secs_f64() * 1000.0;
    println!("lcg(100m): {:.2} ms (result={}, sink={})", time_lcg, state, sink);

    // --- 3. SIEVE(10M) ---
    let limit = 10_000_000;
    let mut sieve = vec![true; limit + 1];
    sieve[0] = false;
    sieve[1] = false;

    let t0 = Instant::now();
    let mut i = 2;
    while i * i <= limit {
        if sieve[i] {
            let mut j = i * i;
            while j <= limit {
                sieve[j] = false;
                j += i;
            }
        }
        i += 1;
    }
    let prime_count = sieve.iter().filter(|&&x| x).count();
    let time_sieve = t0.elapsed().as_secs_f64() * 1000.0;
    println!("sieve: {:.2} ms (primes={})", time_sieve, prime_count);

    // --- 4. JSON (NO STDLIB) ---
    println!("json: N/A (Stdlib Penalty Applied)");
}
