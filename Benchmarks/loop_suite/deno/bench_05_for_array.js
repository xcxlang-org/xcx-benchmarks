// const { performance } = require('perf_hooks');

const items = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10];
let counter = 0;
const t0 = performance.now();
for (let x = 0; x < 100000; x++) {
    for (const el of items) {
        counter += el;
    }
}
const t1 = performance.now();
console.log(`[05] For Array: ${(t1 - t0).toFixed(2)} ms`);
