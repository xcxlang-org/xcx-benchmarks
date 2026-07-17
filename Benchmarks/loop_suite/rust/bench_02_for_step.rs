use std::time::Instant;
fn main() {
    let mut counter = 0i64; let t0 = Instant::now();
    for a in (0..=998).step_by(2) { for b in (0..=998).step_by(2) { for c in (0..=998).step_by(2) { counter += 1; std::hint::black_box(&mut counter); } } }
    println!("[02] For Step: {:.2} ms (c={})", t0.elapsed().as_secs_f64() * 1000.0, counter);
}