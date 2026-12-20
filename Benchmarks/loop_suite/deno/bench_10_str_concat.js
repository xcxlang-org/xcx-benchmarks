// const { performance } = require('perf_hooks');

let s = "";
const t0 = performance.now();
for (let i = 0; i < 100000; i++) {
    s += "a";
}
const t1 = performance.now();
console.log(`[10] Str Concat 100k: ${(t1 - t0).toFixed(2)} ms (len=${s.length})`);
