use std::time::Instant;
fn main() {
    let mut counter = 0i64; let t0 = Instant::now();
    for _ in 0..1000 { for _ in 0..1000 { for _ in 0..1000 { counter += 1; std::hint::black_box(&mut counter); } } }
    println!("[01] Triple For: {:.2} ms (c={})", t0.elapsed().as_secs_f64() * 1000.0, counter);
}