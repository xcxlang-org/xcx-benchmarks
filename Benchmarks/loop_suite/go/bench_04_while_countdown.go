package main

import (
	"fmt"
	"time"
)

func main() {
	counter := 0
	a := 1000
	t0 := time.Now()

	for a > 0 {
		b := 1000
		for b > 0 {
			c := 1000
			for c > 0 {
				counter++
				c--
			}
			b--
		}
		a--
	}

	ms := float64(time.Since(t0).Microseconds()) / 1000.0
	fmt.Printf("[04] While Down: %.2f ms (c=%d)\n", ms, counter)
}
