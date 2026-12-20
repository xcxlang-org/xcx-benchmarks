import time
import os

fn main() {
    mut counter := 0
    t0 := time.now()
    lim := os.args.len / 100

    for _ in 0 .. 500 {
        for _ in 0 .. 500 {
            for _ in 0 .. 500 {
                counter += 1 + (counter & lim)
            }
        }
    }

    ms := f64((time.now() - t0).microseconds()) / 1000.0
    println('[02] For Step: ${ms:.2f} ms (c=$counter)')
}