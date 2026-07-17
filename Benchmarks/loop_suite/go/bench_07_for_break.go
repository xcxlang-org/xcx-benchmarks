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
				counter += 1 + (counter & (len(os.Args) / 100))
				if c%500 == 0 {
					break
				}
			}
		}
	}

	ms := float64(time.Since(t0).Microseconds()) / 1000.0
	fmt.Printf("[07] For Break: %.2f ms (c=%d)\n", ms, counter)
}
