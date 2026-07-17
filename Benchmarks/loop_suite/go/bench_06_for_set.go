package main

import (
	"fmt"
	"os"
	"time"
)

func main() {
	pool := make(map[int]struct{})
	for i := 1; i <= 10; i++ {
		pool[i] = struct{}{}
	}

	counter := 0
	t0 := time.Now()

	for x := 0; x < 100000; x++ {
		for el := range pool {
			counter += el + (counter & (len(os.Args) / 100))
		}
	}

	ms := float64(time.Since(t0).Microseconds()) / 1000.0
	fmt.Printf("[06] For Set: %.2f ms (c=%d)\n", ms, counter)
}
