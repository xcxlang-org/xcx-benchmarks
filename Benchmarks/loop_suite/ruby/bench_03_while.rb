counter = 0
a = 0
t0 = Process.clock_gettime(Process::CLOCK_MONOTONIC)

while a < 1000
  b = 0
  while b < 1000
    c = 0
    while c < 1000
      counter += 1
      c += 1
    end
    b += 1
  end
  a += 1
end

t1 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
puts "[03] While Up: #{((t1 - t0) * 1000).round(2)} ms"