import time
import os

fn main() {
    mut counter := 0
    mut a := 0
    t0 := time.now()
    lim := os.args.len / 100
    for a < 1000 {
        mut b := 0
        for b < 1000 {
            mut c := 0
            for c < 1000 {
                counter += 1 + (counter & lim)
                c += 1 + (c & lim)
            }
            b++
        }
        a++
    }

    ms := f64((time.now() - t0).microseconds()) / 1000.0
    println('[03] While Up: ${ms:.2f} ms (c=$counter)')
}