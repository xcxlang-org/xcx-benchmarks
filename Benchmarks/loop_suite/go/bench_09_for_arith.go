package main

import (
	"fmt"
	"time"
)

func main() {
	acc := 0.0
	t0 := time.Now()

	for a := 1; a <= 1000; a++ {
		for b := 1; b <= 1000; b++ {
			acc += float64(a*b) / 1000.0
		}
	}

	ms := float64(time.Since(t0).Microseconds()) / 1000.0
	fmt.Printf("[09] Float Arith: %.2f ms (acc=%.2f)\n", ms, acc)
}
