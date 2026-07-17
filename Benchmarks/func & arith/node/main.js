const { performance } = require('perf_hooks');
const MOD = 4294967296n;

function add(a, b) {
    return (a + b) % MOD;
}

function mul(x, y) {
    return (add(x, y) * 2n) % MOD;
}

const n = 1000000;

// --- 1. CROSS_FUNC 1M ---
let acc = 0n;
let t1 = performance.now();
for (let i = 0; i < n; i++) {
    acc = (mul(acc, 1n)) % MOD;
}
let crossElapsed = performance.now() - t1;
let printAcc = acc >= 2147483648n ? acc - MOD : acc;
console.log(`cross_func 1M: ${Math.round(crossElapsed)} ms (acc=${printAcc})`);

// --- 2. INLINE_ARITH 1M ---
let acc2 = 0n;
let t2 = performance.now();
for (let i = 0; i < n; i++) {
    acc2 = ((acc2 + 1n) * 2n) % MOD;
}
let inlineElapsed = performance.now() - t2;
let printAcc2 = acc2 >= 2147483648n ? acc2 - MOD : acc2;
console.log(`inline_arith 1M: ${Math.round(inlineElapsed)} ms (acc2=${printAcc2})`);

// --- 3. ARRAY ALLOC & TRAVERSE 1M ---
let t3 = performance.now();
let arr = [];
for (let i = 0; i < n; i++) {
    arr.push([i, i * 2]);
}
let total = 0n;
for (let item of arr) {
    total += BigInt(item[0]) + BigInt(item[1]);
}
let allocElapsed = performance.now() - t3;
console.log(`array_alloc_1m: ${Math.round(allocElapsed)} ms (sum=${total})`);