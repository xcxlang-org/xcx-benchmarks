// const { performance } = require('perf_hooks');

let counter = 0;
let a = 0;
const t0 = performance.now();
while (a < 1000) {
    let b = 0;
    while (b < 1000) {
        let c = 0;
        while (c < 1000) {
            counter++;
            c++;
        }
        b++;
    }
    a++;
}
const t1 = performance.now();
console.log(`[03] While Up: ${(t1 - t0).toFixed(2)} ms`);
