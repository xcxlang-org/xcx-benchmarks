import time
import os

fn main() {
    mut counter := 0
    mut a := 1000
    t0 := time.now()
    lim := os.args.len / 100

    for a > 0 {
        mut b := 1000
        for b > 0 {
            mut c := 1000
            for c > 0 {
                counter += 1 + (counter & lim)
                c -= 1 + (c & lim)
            }
            b--
        }
        a--
    }

    ms := f64((time.now() - t0).microseconds()) / 1000.0
    println('[04] While Down: ${ms:.2f} ms (c=$counter)')
}