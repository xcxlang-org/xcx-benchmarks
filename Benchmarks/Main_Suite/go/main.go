package main

import (
	"encoding/json"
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
	var sink int64 = 0
	iters := 100000000
	t2 := time.Now()
	for i := 0; i < iters; i++ {
		state = (state*1103515245 + 12345) % 2147483648
		sink = (sink + state) % 2147483648
	}
	t3 := time.Now()
	fmt.Printf("lcg(100m): %.2f ms (result=%d, sink=%d)\n", float64(t3.Sub(t2).Microseconds())/1000.0, state, sink)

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

	// --- 4. JSON (STDLIB) ---
	type user struct {
		ID     int      `json:"id"`
		Name   string   `json:"name"`
		Active bool     `json:"active"`
		Tags   []string `json:"tags"`
	}
	users := make([]user, 1000)
	for i := range users {
		users[i] = user{ID: i, Name: fmt.Sprintf("User_%d", i), Active: true, Tags: []string{"a", "b"}}
	}
	payload, err := json.Marshal(users)
	if err != nil {
		panic(err)
	}

	t6 := time.Now()
	var data []user
	if err := json.Unmarshal(payload, &data); err != nil {
		panic(err)
	}
	extracted := data[499].Name
	t7 := time.Now()
	fmt.Printf("json: %.2f ms (extracted=%s)\n", float64(t7.Sub(t6).Microseconds())/1000.0, extracted)
}
