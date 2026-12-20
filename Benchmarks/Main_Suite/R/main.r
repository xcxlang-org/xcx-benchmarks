# --- 1. FIB(30) ---
fib <- function(n) {
  if (n <= 1) return(n)
  return(fib(n - 1) + fib(n - 2))
}

t0 <- proc.time()["elapsed"]
res_fib <- fib(30)
t1 <- proc.time()["elapsed"]
cat(sprintf("fib(30): %.2f ms (result=%d)\n", (t1 - t0) * 1000, res_fib))

# --- 2. LCG(100M) ---
# R numerics are doubles; state * 1103515245 exceeds 2^53 and would lose
# precision. Exact multiply-mod-2^31 via 16-bit decomposition:
# s = s0 + s1*2^16  =>  s*m mod 2^31 = ((s0*m) mod 2^31 + ((s1*m) mod 2^15)*2^16) mod 2^31
state <- 1
sink <- 0
iters <- 100000000
m <- 1103515245
t2 <- proc.time()["elapsed"]
for (i in 1:iters) {
  s0 <- state %% 65536
  s1 <- state %/% 65536
  state <- ((s0 * m) %% 2147483648 + ((s1 * m) %% 32768) * 65536 + 12345) %% 2147483648
  sink <- (sink + state) %% 2147483648
}
t3 <- proc.time()["elapsed"]
cat(sprintf("lcg(100m): %.2f ms (result=%d, sink=%d)\n", (t3 - t2) * 1000, state, sink))

# --- 3. SIEVE(10M) ---
limit <- 10000000
sieve <- rep(TRUE, limit)
sieve[1] <- FALSE

t4 <- proc.time()["elapsed"]
for (i in 2:floor(sqrt(limit))) {
  if (sieve[i]) {
    for (j in seq(i * i, limit, by = i)) {
      sieve[j] <- FALSE
    }
  }
}
prime_count <- sum(sieve)
t5 <- proc.time()["elapsed"]
cat(sprintf("sieve: %.2f ms (primes=%d)\n", (t5 - t4) * 1000, prime_count))

# --- 4. JSON (BRAK W STDLIB) ---
cat("json: N/A (Stdlib Penalty Applied)\n")
