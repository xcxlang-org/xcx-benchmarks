package main

import (
	"fmt"
	"strings"
	"time"
)

func main() {
	var s strings.Builder
	t0 := time.Now()

	for i := 0; i < 100000; i++ {
		s.WriteString("a")
	}

	ms := float64(time.Since(t0).Microseconds()) / 1000.0
	fmt.Printf("[10] Str Concat 100k: %.2f ms (len=%d)\n", ms, s.Len())
}
