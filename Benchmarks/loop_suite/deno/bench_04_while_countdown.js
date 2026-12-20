// const { performance } = require('perf_hooks');

let counter = 0;
let a = 1000;
const t0 = performance.now();
while (a > 0) {
    let b = 1000;
    while (b > 0) {
        let c = 1000;
        while (c > 0) {
            counter++;
            c--;
        }
        b--;
    }
    a--;
}
const t1 = performance.now();
console.log(`[04] While Down: ${(t1 - t0).toFixed(2)} ms`);
