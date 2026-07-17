counter <- 0
a <- 0
t0 <- proc.time()["elapsed"]

while (a < 1000) {
  b <- 0
  while (b < 1000) {
    c <- 0
    while (c < 1000) {
      counter <- counter + 1
      c <- c + 1
    }
    b <- b + 1
  }
  a <- a + 1
}

t1 <- proc.time()["elapsed"]
cat(sprintf("[03] While Up: %.2f ms\n", (t1 - t0) * 1000))