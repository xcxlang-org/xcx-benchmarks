import time
import os

fn main() {
    mut s := ''
    t0 := time.now()

    for _ in 0 .. 100000 {
        s += 'a'
    }

    ms := f64((time.now() - t0).microseconds()) / 1000.0
    println('[10] Str Concat 100k: ${ms:.2f} ms (len=${s.len})')
}