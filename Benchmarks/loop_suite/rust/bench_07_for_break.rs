use std::time::Instant;
fn main() {
    let mut counter = 0i64; let t0 = Instant::now();
    for _ in 0..1000 { 
        for _ in 0..1000 { 
            for c in 1..=1000 { 
                counter += 1; std::hint::black_box(&mut counter);
                if c % 500 == 0 { 
                    break; 
                } 
            } 
        } 
    }
    println!("[07] For Break: {:.2} ms (c={})", t0.elapsed().as_secs_f64() * 1000.0, counter);
}