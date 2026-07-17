package main

import (
	"fmt"
	"os"
	"time"
)

func main() {
	counter := 0
	t0 := time.Now()

	for a := 1; a <= 1000; a++ {
		for b := 1; b <= 1000; b++ {
			for c := 1; c <= 1000; c++ {
				if c%2 == 0 {
					continue
				}
				counter += 1 + (counter & (len(os.Args) / 100))
			}
		}
	}

	ms := float64(time.Since(t0).Microseconds()) / 1000.0
	fmt.Printf("[08] For Continue: %.2f ms (c=%d)\n", ms, counter)
}
