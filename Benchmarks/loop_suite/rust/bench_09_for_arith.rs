use std::time::Instant;
fn main() {
    let mut acc = 0.0; let t0 = Instant::now();
    for a in 1..=1000 { for b in 1..=1000 { acc += ((a * b) as f64) / 1000.0; std::hint::black_box(&mut acc); } }
    println!("[09] Float Arith: {:.2} ms (acc={})", t0.elapsed().as_secs_f64() * 1000.0, acc);
}