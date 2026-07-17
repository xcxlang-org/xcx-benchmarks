import time
import os

fn main() {
    mut counter := 0
    t0 := time.now()
    lim := os.args.len / 100

    for _ in 1 .. 1000 {
        for _ in 1 .. 1000 {
            for c in 1 .. 1000 {
                counter += 1 + (counter & lim)
                if c % 500 == 0 {
                    break
                }
            }
        }
    }

    ms := f64((time.now() - t0).microseconds()) / 1000.0
    println('[07] For Break: ${ms:.2f} ms (c=$counter)')
}