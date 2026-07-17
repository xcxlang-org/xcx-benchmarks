package main

import (
	"fmt"
	"os"
	"time"
)

func main() {
	items := []int{1, 2, 3, 4, 5, 6, 7, 8, 9, 10}
	counter := 0
	t0 := time.Now()

	for x := 0; x < 100000; x++ {
		for _, el := range items {
			counter += el + (counter & (len(os.Args) / 100))
		}
	}

	ms := float64(time.Since(t0).Microseconds()) / 1000.0
	fmt.Printf("[05] For Array: %.2f ms (c=%d)\n", ms, counter)
}
