// const { performance } = require('perf_hooks');
// All intermediates stay < 2^34 (values reduced mod 2^32 before doubling), well below 2^53, so plain doubles are exact.
const MOD = 4294967296;

function add(a, b) {
    return (a + b) % MOD;
}

function mul(x, y) {
    return (add(x, y) * 2) % MOD;
}

const n = 1000000;

// --- 1. CROSS_FUNC 1M ---
let acc = 0;
let t1 = performance.now();
for (let i = 0; i < n; i++) {
    acc = mul(acc, 1) % MOD;
}
let crossElapsed = performance.now() - t1;
let printAcc = acc >= 2147483648 ? acc - MOD : acc;
console.log(`cross_func 1M: ${Math.round(crossElapsed)} ms (acc=${printAcc})`);

// --- 2. INLINE_ARITH 1M ---
let acc2 = 0;
let t2 = performance.now();
for (let i = 0; i < n; i++) {
    acc2 = ((acc2 + 1) * 2) % MOD;
}
let inlineElapsed = performance.now() - t2;
let printAcc2 = acc2 >= 2147483648 ? acc2 - MOD : acc2;
console.log(`inline_arith 1M: ${Math.round(inlineElapsed)} ms (acc2=${printAcc2})`);

// --- 3. ARRAY ALLOC & TRAVERSE 1M ---
let t3 = performance.now();
const arr = [];
for (let i = 0; i < n; i++) {
    arr.push(i);
    arr.push(i * 2);
}
let total = 0;
for (let i = 0; i < n; i++) {
    total += arr[2 * i] + arr[2 * i + 1];
}
let allocElapsed = performance.now() - t3;
console.log(`array_alloc_1m: ${Math.round(allocElapsed)} ms (sum=${total})`);
