// const { performance } = require('perf_hooks');

let acc = 0.0;
const t0 = performance.now();
for (let a = 1; a <= 1000; a++) {
    for (let b = 1; b <= 1000; b++) {
        acc += (a * b) / 1000.0;
    }
}
const t1 = performance.now();
console.log(`[09] Float Arith: ${(t1 - t0).toFixed(2)} ms`);
