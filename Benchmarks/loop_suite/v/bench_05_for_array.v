import time
import os

fn main() {
    items := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
    mut counter := 0
    t0 := time.now()
    lim := os.args.len / 100

    for _ in 0 .. 100000 {
        for el in items {
            counter += el + (counter & lim)
        }
    }

    ms := f64((time.now() - t0).microseconds()) / 1000.0
    println('[05] For Array: ${ms:.2f} ms (c=$counter)')
}