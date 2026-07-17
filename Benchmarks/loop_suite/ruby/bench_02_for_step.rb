counter = 0
t0 = Process.clock_gettime(Process::CLOCK_MONOTONIC)

(0..998).step(2) do
  (0..998).step(2) do
    (0..998).step(2) do
      counter += 1
    end
  end
end

t1 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
puts "[02] For Step: #{((t1 - t0) * 1000).round(2)} ms"