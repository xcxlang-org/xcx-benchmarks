acc <- 0.0
t0 <- proc.time()["elapsed"]

for (a in 1:1000) {
  for (b in 1:1000) {
    acc <- acc + (a * b) / 1000.0
  }
}

t1 <- proc.time()["elapsed"]
cat(sprintf("[09] Float Arith: %.2f ms\n", (t1 - t0) * 1000))