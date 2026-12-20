use std::time::Instant;
fn main() {
    let mut s = String::new(); let t0 = Instant::now();
    for _ in 0..100000 {
        s = s + "a";
    }
    println!("[10] Str Concat 100k: {:.2} ms (len={})", t0.elapsed().as_secs_f64() * 1000.0, s.len());
}
