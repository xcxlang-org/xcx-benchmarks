// const { performance } = require('perf_hooks');

// --- 1. FIB(30) ---
function fib(n) {
    if (n <= 1) return n;
    return fib(n - 1) + fib(n - 2);
}

let t0 = performance.now();
let resFib = fib(30);
let t1 = performance.now();
console.log(`fib(30): ${(t1 - t0).toFixed(2)} ms (result=${resFib})`);

// --- 2. LCG(100M) ---
let state = 1;
let sink = 0;
let iters = 100000000;
let t2 = performance.now();
for (let i = 0; i < iters; i++) {
    state = ((Math.imul(state, 1103515245) >>> 0) + 12345) % 2147483648;
    sink = (sink + state) % 2147483648;
}
let t3 = performance.now();
console.log(`lcg(100m): ${(t3 - t2).toFixed(2)} ms (result=${state}, sink=${sink})`);

// --- 3. SIEVE(10M) ---
const limit = 10000000;
const sieve = new Uint8Array(limit + 1).fill(1);
sieve[0] = 0;
sieve[1] = 0;

let t4 = performance.now();
for (let i = 2; i * i <= limit; i++) {
    if (sieve[i]) {
        for (let j = i * i; j <= limit; j += i) {
            sieve[j] = 0;
        }
    }
}
let primeCount = 0;
for (let i = 2; i <= limit; i++) {
    if (sieve[i]) primeCount++;
}
let t5 = performance.now();
console.log(`sieve: ${(t5 - t4).toFixed(2)} ms (primes=${primeCount})`);

// --- 4. JSON (STDLIB) ---
let payloadArr = [];
for (let i = 0; i < 1000; i++) {
    payloadArr.push({ id: i, name: `User_${i}`, active: true, tags: ["a", "b"] });
}
let jsonPayload = JSON.stringify(payloadArr);

let t6 = performance.now();
let data = JSON.parse(jsonPayload);
let extractedName = data[499].name;
let t7 = performance.now();
console.log(`json: ${(t7 - t6).toFixed(2)} ms (extracted=${extractedName})`);
