counter <- 0
t0 <- proc.time()["elapsed"]

for (a in 1:1000) {
  for (b in 1:1000) {
    for (c in 1:1000) {
      if (c %% 2 == 0) {
        next
      }
      counter <- counter + 1
    }
  }
}

t1 <- proc.time()["elapsed"]
cat(sprintf("[08] For Continue: %.2f ms\n", (t1 - t0) * 1000))