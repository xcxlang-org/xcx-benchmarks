use std::time::Instant;
fn main() {
    let mut counter = 0i64; let mut a = 0; let t0 = Instant::now();
    while a < 1000 { let mut b = 0; while b < 1000 { let mut c = 0; while c < 1000 { counter += 1; std::hint::black_box(&mut counter); c += 1; } b += 1; } a += 1; }
    println!("[03] While Up: {:.2} ms (c={})", t0.elapsed().as_secs_f64() * 1000.0, counter);
}