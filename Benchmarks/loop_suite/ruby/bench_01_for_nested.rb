counter = 0
t0 = Process.clock_gettime(Process::CLOCK_MONOTONIC)

1000.times do
  1000.times do
    1000.times do
      counter += 1
    end
  end
end

t1 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
puts "[01] Triple For: #{((t1 - t0) * 1000).round(2)} ms"