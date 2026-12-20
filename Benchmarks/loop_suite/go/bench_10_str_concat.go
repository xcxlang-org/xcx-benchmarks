package main

import (
	"fmt"
	"time"
)

func main() {
	s := ""
	t0 := time.Now()

	for i := 0; i < 100000; i++ {
		s = s + "a"
	}

	ms := float64(time.Since(t0).Microseconds()) / 1000.0
	fmt.Printf("[10] Str Concat 100k: %.2f ms (len=%d)\n", ms, len(s))
}
