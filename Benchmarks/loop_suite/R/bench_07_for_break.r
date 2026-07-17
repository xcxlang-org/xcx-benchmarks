counter <- 0
t0 <- proc.time()["elapsed"]

for (a in 1:1000) {
  for (b in 1:1000) {
    for (c in 1:1000) {
      counter <- counter + 1
      if (c %% 500 == 0) {
        break
      }
    }
  }
}

t1 <- proc.time()["elapsed"]
cat(sprintf("[07] For Break: %.2f ms\n", (t1 - t0) * 1000))