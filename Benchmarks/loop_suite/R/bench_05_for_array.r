items <- c(1, 2, 3, 4, 5, 6, 7, 8, 9, 10)
counter <- 0
t0 <- proc.time()["elapsed"]

for (x in 1:100000) {
  for (el in items) {
    counter <- counter + el
  }
}

t1 <- proc.time()["elapsed"]
cat(sprintf("[05] For Array: %.2f ms\n", (t1 - t0) * 1000))