use std::time::Instant;
fn main() {
    let items = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]; let mut counter = 0i64; let t0 = Instant::now();
    for _ in 0..100000 { 
        for el in items.iter() { 
            counter += el; std::hint::black_box(&mut counter);
        } 
    }
    println!("[05] For Array: {:.2} ms (c={})", t0.elapsed().as_secs_f64() * 1000.0, counter);
}