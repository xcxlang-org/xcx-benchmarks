// const { performance } = require('perf_hooks');

let counter = 0;
const t0 = performance.now();
for (let a = 0; a < 1000; a++) {
    for (let b = 0; b < 1000; b++) {
        for (let c = 1; c <= 1000; c++) {
            if (c % 2 === 0) continue;
            counter++;
        }
    }
}
const t1 = performance.now();
console.log(`[08] For Continue: ${(t1 - t0).toFixed(2)} ms`);
