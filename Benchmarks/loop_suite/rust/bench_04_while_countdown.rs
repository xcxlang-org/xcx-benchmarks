use std::time::Instant;
fn main() {
    let mut counter = 0i64; let mut a = 1000; let t0 = Instant::now();
    while a > 0 { let mut b = 1000; while b > 0 { let mut c = 1000; while c > 0 { counter += 1; std::hint::black_box(&mut counter); c -= 1; } b -= 1; } a -= 1; }
    println!("[04] While Down: {:.2} ms (c={})", t0.elapsed().as_secs_f64() * 1000.0, counter);
}