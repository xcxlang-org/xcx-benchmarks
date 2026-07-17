use std::time::Instant;

fn add(a: i64, b: i64) -> i64 {
    (a + b) % 4294967296
}

fn mul(x: i64, y: i64) -> i64 {
    (add(x, y) * 2) % 4294967296
}

#[derive(Clone, Copy)]
struct Pair { a: i64, b: i64 }

fn main() {
    let n = 1_000_000;

    // --- 1. CROSS_FUNC 1M ---
    let mut acc: i64 = 0;
    let t0 = Instant::now();
    for _ in 0..n {
        acc = (mul(acc, 1)) % 4294967296;
    }
    let cross_ms = t0.elapsed().as_secs_f64() * 1000.0;
    let print_acc = if acc >= 2147483648 { acc - 4294967296 } else { acc };
    println!("cross_func 1M: {} ms (acc={})", cross_ms.round() as i64, print_acc);

    // --- 2. INLINE_ARITH 1M ---
    let mut acc2: i64 = 0;
    let t0 = Instant::now();
    for _ in 0..n {
        acc2 = ((acc2 + 1) * 2) % 4294967296;
    }
    let inline_ms = t0.elapsed().as_secs_f64() * 1000.0;
    let print_acc2 = if acc2 >= 2147483648 { acc2 - 4294967296 } else { acc2 };
    println!("inline_arith 1M: {} ms (acc2={})", inline_ms.round() as i64, print_acc2);

    // --- 3. ARRAY ALLOC & TRAVERSE 1M ---
    let t0 = Instant::now();
    let mut arr: Vec<Pair> = Vec::with_capacity(n);
    for i in 0..n {
        arr.push(Pair { a: i as i64, b: (i as i64) * 2 });
    }
    let mut total: i64 = 0;
    for p in &arr {
        total += p.a + p.b;
    }
    let alloc_ms = t0.elapsed().as_secs_f64() * 1000.0;
    println!("array_alloc_1m: {} ms (sum={})", alloc_ms.round() as i64, total);
}