counter = 0
a = 1000
t0 = Process.clock_gettime(Process::CLOCK_MONOTONIC)

while a > 0
  b = 1000
  while b > 0
    c = 1000
    while c > 0
      counter += 1
      c -= 1
    end
    b -= 1
  end
  a -= 1
end

t1 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
puts "[04] While Down: #{((t1 - t0) * 1000).round(2)} ms"