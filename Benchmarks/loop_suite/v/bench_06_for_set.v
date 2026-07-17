import time
import os

fn main() {
    mut pool := map[int]bool{}
    for x in 1 .. 11 {
        pool[x] = true
    }
    mut counter := 0
    t0 := time.now()
    lim := os.args.len / 100

    for _ in 0 .. 100000 {
        for el, _ in pool {
            counter += el + (counter & lim)
        }
    }

    ms := f64((time.now() - t0).microseconds()) / 1000.0
    println('[06] For Set: ${ms:.2f} ms (c=$counter)')
}