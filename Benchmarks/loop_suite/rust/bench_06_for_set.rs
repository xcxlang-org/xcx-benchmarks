use std::time::Instant;
use std::collections::HashSet;
fn main() {
    let pool: HashSet<i32> = (1..=10).collect();
    let mut counter = 0i64; let t0 = Instant::now();
    for _ in 0..100000 { 
        for el in &pool { 
            counter += *el as i64; std::hint::black_box(&mut counter);
        } 
    }
    println!("[06] For Set: {:.2} ms (c={})", t0.elapsed().as_secs_f64() * 1000.0, counter);
}