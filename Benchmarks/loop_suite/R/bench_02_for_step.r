counter <- 0
t0 <- proc.time()["elapsed"]

for (a in seq(0, 998, by = 2)) {
  for (b in seq(0, 998, by = 2)) {
    for (c in seq(0, 998, by = 2)) {
      counter <- counter + 1
    }
  }
}

t1 <- proc.time()["elapsed"]
cat(sprintf("[02] For Step: %.2f ms\n", (t1 - t0) * 1000))