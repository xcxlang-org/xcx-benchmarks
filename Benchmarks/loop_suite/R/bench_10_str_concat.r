s <- ""
t0 <- proc.time()["elapsed"]

for (i in 1:100000) {
  s <- paste0(s, "a")
}

t1 <- proc.time()["elapsed"]
cat(sprintf("[10] Str Concat 100k: %.2f ms\n", (t1 - t0) * 1000))