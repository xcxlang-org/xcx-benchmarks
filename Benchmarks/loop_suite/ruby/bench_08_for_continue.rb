counter = 0
t0 = Process.clock_gettime(Process::CLOCK_MONOTONIC)

1000.times do
  1000.times do
    1000.times do |c|
      next if c % 2 == 0
      counter += 1
    end
  end
end

t1 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
puts "[08] For Continue: #{((t1 - t0) * 1000).round(2)} ms"