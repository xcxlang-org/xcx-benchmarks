package main

import (
	"fmt"
	"time"
)

func main() {
	counter := 0
	t0 := time.Now()

	for a := 1; a <= 1000; a++ {
		for b := 1; b <= 1000; b++ {
			for c := 1; c <= 1000; c++ {
				counter++
			}
		}
	}

	ms := float64(time.Since(t0).Microseconds()) / 1000.0
	fmt.Printf("[01] Triple For: %.2f ms (c=%d)\n", ms, counter)
}
