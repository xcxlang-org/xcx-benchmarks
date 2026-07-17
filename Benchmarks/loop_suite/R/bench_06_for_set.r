pool <- 1:10
counter <- 0
t0 <- proc.time()["elapsed"]

for (x in 1:100000) {
  for (el in pool) {
    counter <- counter + el
  }
}

t1 <- proc.time()["elapsed"]
cat(sprintf("[06] For Set: %.2f ms\n", (t1 - t0) * 1000))