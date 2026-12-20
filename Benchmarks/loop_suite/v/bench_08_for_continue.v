import time
import os

fn main() {
    mut counter := 0
    t0 := time.now()
    lim := os.args.len / 100

    for _ in 1 .. 1001 {
        for _ in 1 .. 1001 {
            for c in 1 .. 1001 {
                if c % 2 == 0 {
                    continue
                }
                counter += 1 + (counter & lim)
            }
        }
    }

    ms := f64((time.now() - t0).microseconds()) / 1000.0
    println('[08] For Continue: ${ms:.2f} ms (c=$counter)')
}