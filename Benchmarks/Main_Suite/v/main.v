import json
import time

struct User {
	id     int
	name   string
	active bool
	tags   []string
}

fn fib(n int) int {
    if n <= 1 { return n }
    return fib(n - 1) + fib(n - 2)
}

fn main() {
    // --- 1. FIB(30) ---
    t0 := time.sys_mono_now()
    res_fib := fib(30)
    t1 := time.sys_mono_now()
    println('fib(30): ' + (f64(t1 - t0) / 1000000.0).str() + ' ms (result=' + res_fib.str() + ')')

    // --- 2. LCG(100M) ---
    mut state := i64(1)
    mut sink := i64(0)
    iters := 100_000_000
    t2 := time.sys_mono_now()
    for _ in 0 .. iters {
        state = (state * 1103515245 + 12345) % 2147483648
        sink = (sink + state) % 2147483648
    }
    t3 := time.sys_mono_now()
    println('lcg(100m): ' + (f64(t3 - t2) / 1000000.0).str() + ' ms (result=' + state.str() + ', sink=' + sink.str() + ')')

    // --- 3. SIEVE(10M) ---
    limit := 10_000_000
    mut sieve := []bool{len: limit + 1, init: true}
    sieve[0] = false
    sieve[1] = false

    t4 := time.sys_mono_now()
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
    t5 := time.sys_mono_now()
    println('sieve: ' + (f64(t5 - t4) / 1000000.0).str() + ' ms (primes=' + prime_count.str() + ')')

    // --- 4. JSON (STDLIB) ---
    mut payload := '['
    for n in 0 .. 1000 {
        payload += '{"id":' + n.str() + ',"name":"User_' + n.str() + '","active":true,"tags":["a","b"]}'
        if n < 999 {
            payload += ','
        }
    }
    payload += ']'

    t6 := time.sys_mono_now()
    data := json.decode([]User, payload) or { panic(err) }
    extracted := data[499].name
    t7 := time.sys_mono_now()
    println('json: ' + (f64(t7 - t6) / 1000000.0).str() + ' ms (extracted=' + extracted + ')')
}
