import time

struct Pair {
    a i64
    b i64
}

fn add(a i64, b i64) i64 {
    return (a + b) % 4294967296
}

fn mul(x i64, y i64) i64 {
    return (add(x, y) * 2) % 4294967296
}

fn main() {
    n := 1000000
    mut acc := i64(0)

    // --- 1. CROSS_FUNC 1M ---
    t0 := time.now()
    for _ in 0 .. n {
        acc = (mul(acc, 1)) % 4294967296
    }
    t1 := time.now()
    mut cross_ms := f64((t1 - t0).microseconds()) / 1000.0
    mut print_acc := acc
    if print_acc >= 2147483648 { print_acc -= 4294967296 }
    println('cross_func 1M: ${cross_ms:.0f} ms (acc=$print_acc)')

    // --- 2. INLINE_ARITH 1M ---
    mut acc2 := i64(0)
    t2 := time.now()
    for _ in 0 .. n {
        acc2 = ((acc2 + 1) * 2) % 4294967296
    }
    t3 := time.now()
    mut inline_ms := f64((t3 - t2).microseconds()) / 1000.0
    mut print_acc2 := acc2
    if print_acc2 >= 2147483648 { print_acc2 -= 4294967296 }
    println('inline_arith 1M: ${inline_ms:.0f} ms (acc2=$print_acc2)')

    // --- 3. ARRAY ALLOC & TRAVERSE 1M ---
    t4 := time.now()
    mut arr := []Pair{len: n}
    for i in 0 .. n {
        arr[i] = Pair{i64(i), i64(i) * 2}
    }
    mut total := i64(0)
    for p in arr {
        total += p.a + p.b
    }
    t5 := time.now()
    mut alloc_ms := f64((t5 - t4).microseconds()) / 1000.0
    println('array_alloc_1m: ${alloc_ms:.0f} ms (sum=$total)')
}