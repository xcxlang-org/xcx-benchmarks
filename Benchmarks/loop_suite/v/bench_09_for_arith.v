import time
import os

fn main() {
    mut acc := 0.0
    t0 := time.now()
    lim := os.args.len / 100
    for a in 1 .. 1001 {
        for b in 1 .. 1001 {
            acc += f64(a * b) / 1000.0 + f64(int(acc) & lim)
        }
    }

    ms := f64((time.now() - t0).microseconds()) / 1000.0
    println('[09] Float Arith: ${ms:.2f} ms (acc=$acc)')
}