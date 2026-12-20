add <- function(a, b) {
    (a + b) %% 4294967296
}

mul <- function(x, y) {
    (add(x, y) * 2) %% 4294967296
}

n <- 1000000

# --- 1. CROSS_FUNC 1M ---
acc <- 0
t1 <- proc.time()["elapsed"]
for (i in 1:n) {
    acc <- mul(acc, 1) %% 4294967296
}
cross_elapsed <- (proc.time()["elapsed"] - t1) * 1000
print_acc <- ifelse(acc >= 2147483648, acc - 4294967296, acc)
cat(sprintf("cross_func 1M: %.0f ms (acc=%d)\n", cross_elapsed, print_acc))

# --- 2. INLINE_ARITH 1M ---
acc2 <- 0
t2 <- proc.time()["elapsed"]
for (i in 1:n) {
    acc2 <- ((acc2 + 1) * 2) %% 4294967296
}
inline_elapsed <- (proc.time()["elapsed"] - t2) * 1000
print_acc2 <- ifelse(acc2 >= 2147483648, acc2 - 4294967296, acc2)
cat(sprintf("inline_arith 1M: %.0f ms (acc2=%d)\n", inline_elapsed, print_acc2))

# --- 3. ARRAY ALLOC & TRAVERSE 1M ---
t3 <- proc.time()["elapsed"]
arr <- numeric(0)
for (i in 0:(n - 1)) {
    arr[length(arr) + 1L] <- i
    arr[length(arr) + 1L] <- i * 2
}
total <- 0
for (i in 0:(n - 1)) {
    total <- total + arr[2 * i + 1] + arr[2 * i + 2]
}
t4 <- proc.time()["elapsed"]
alloc_elapsed <- (t4 - t3) * 1000
cat(sprintf("array_alloc_1m: %.0f ms (sum=%.0f)\n", alloc_elapsed, total))
