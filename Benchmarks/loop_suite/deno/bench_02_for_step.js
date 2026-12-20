// const { performance } = require('perf_hooks');

let counter = 0;
const t0 = performance.now();
for (let a = 0; a <= 998; a += 2) {
    for (let b = 0; b <= 998; b += 2) {
        for (let c = 0; c <= 998; c += 2) {
            counter++;
        }
    }
}
const t1 = performance.now();
console.log(`[02] For Step: ${(t1 - t0).toFixed(2)} ms`);
