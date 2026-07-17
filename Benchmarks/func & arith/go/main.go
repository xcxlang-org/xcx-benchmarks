package main

import (
    "fmt"
    "time"
)

type Pair struct {
    A int64
    B int64
}

func add(a int64, b int64) int64 {
    return (a + b) % 4294967296
}

func mul(x int64, y int64) int64 {
    return (add(x, y) * 2) % 4294967296
}

func main() {
    n := 1000000

    // --- 1. CROSS_FUNC 1M ---
    var acc int64 = 0
    t0 := time.Now()
    for i := 0; i < n; i++ {
        acc = (mul(acc, 1)) % 4294967296
    }
    t1 := time.Now()
    crossMs := float64(t1.Sub(t0).Microseconds()) / 1000.0
    printAcc := acc
    if printAcc >= 2147483648 { printAcc -= 4294967296 }
    fmt.Printf("cross_func 1M: %.0f ms (acc=%d)\n", crossMs, printAcc)

    // --- 2. INLINE_ARITH 1M ---
    var acc2 int64 = 0
    t2 := time.Now()
    for i := 0; i < n; i++ {
        acc2 = ((acc2 + 1) * 2) % 4294967296
    }
    t3 := time.Now()
    inlineMs := float64(t3.Sub(t2).Microseconds()) / 1000.0
    printAcc2 := acc2
    if printAcc2 >= 2147483648 { printAcc2 -= 4294967296 }
    fmt.Printf("inline_arith 1M: %.0f ms (acc2=%d)\n", inlineMs, printAcc2)

    // --- 3. ARRAY ALLOC & TRAVERSE 1M ---
    t4 := time.Now()
    arr := make([]Pair, n)
    for i := 0; i < n; i++ {
        arr[i] = Pair{A: int64(i), B: int64(i) * 2}
    }
    var total int64 = 0
    for _, p := range arr {
        total += p.A + p.B
    }
    t5 := time.Now()
    allocMs := float64(t5.Sub(t4).Microseconds()) / 1000.0
    fmt.Printf("array_alloc_1m: %.0f ms (sum=%d)\n", allocMs, total)
}