package main

import (
	"fmt"
	"math"
	"time"
)

func fib(n int) int {
	if n <= 1 {
		return n
	}
	return fib(n-1) + fib(n-2)
}

func main() {
	// --- 1. FIB(30) ---
	t0 := time.Now()
	resFib := fib(30)
	t1 := time.Now()
	fmt.Printf("fib(30): %.2f ms (result=%d)\n", float64(t1.Sub(t0).Microseconds())/1000.0, resFib)

	// --- 2. LCG(100M) ---
	var state int64 = 1
	iters := 100000000
	t2 := time.Now()
	for i := 0; i < iters; i++ {
		state = (state*1103515245 + 12345) % 2147483648
	}
	t3 := time.Now()
	fmt.Printf("lcg(100m): %.2f ms (result=%d)\n", float64(t3.Sub(t2).Microseconds())/1000.0, state)

	// --- 3. SIEVE(10M) ---
	limit := 10000000
	sieve := make([]bool, limit+1)
	for i := range sieve {
		sieve[i] = true
	}
	sieve[0] = false
	sieve[1] = false

	t4 := time.Now()
	for i := 2; float64(i) <= math.Sqrt(float64(limit)); i++ {
		if sieve[i] {
			for j := i * i; j <= limit; j += i {
				sieve[j] = false
			}
		}
	}
	primeCount := 0
	for i := 2; i <= limit; i++ {
		if sieve[i] {
			primeCount++
		}
	}
	t5 := time.Now()
	fmt.Printf("sieve: %.2f ms (primes=%d)\n", float64(t5.Sub(t4).Microseconds())/1000.0, primeCount)

	// --- 4. JSON (NO STDLIB) ---
	fmt.Println("json: N/A (Stdlib Penalty Applied)")
}
