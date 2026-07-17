package main

import (
	"fmt"
	"time"
)

func main() {
	counter := 0
	a := 0
	t0 := time.Now()

	for a < 1000 {
		b := 0
		for b < 1000 {
			c := 0
			for c < 1000 {
				counter++
				c++
			}
			b++
		}
		a++
	}

	ms := float64(time.Since(t0).Microseconds()) / 1000.0
	fmt.Printf("[03] While Up: %.2f ms (c=%d)\n", ms, counter)
}
