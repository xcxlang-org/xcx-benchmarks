acc = 0.0
t0 = Process.clock_gettime(Process::CLOCK_MONOTONIC)

(1..1000).each do |a|
  (1..1000).each do |b|
    acc += (a * b) / 1000.0
  end
end

t1 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
puts "[09] Float Arith: #{((t1 - t0) * 1000).round(2)} ms"