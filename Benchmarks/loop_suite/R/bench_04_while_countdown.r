counter <- 0
a <- 1000
t0 <- proc.time()["elapsed"]

while (a > 0) {
  b <- 1000
  while (b > 0) {
    c <- 1000
    while (c > 0) {
      counter <- counter + 1
      c <- c - 1
    }
    b <- b - 1
  }
  a <- a - 1
}

t1 <- proc.time()["elapsed"]
cat(sprintf("[04] While Down: %.2f ms\n", (t1 - t0) * 1000))