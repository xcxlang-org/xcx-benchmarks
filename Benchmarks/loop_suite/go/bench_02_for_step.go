package main

import (
	"fmt"
	"time"
)

func main() {
	counter := 0
	t0 := time.Now()

	for a := 0; a <= 998; a += 2 {
		for b := 0; b <= 998; b += 2 {
			for c := 0; c <= 998; c += 2 {
				counter++
			}
		}
	}

	ms := float64(time.Since(t0).Microseconds()) / 1000.0
	fmt.Printf("[02] For Step: %.2f ms (c=%d)\n", ms, counter)
}
