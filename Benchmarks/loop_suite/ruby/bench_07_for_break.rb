counter = 0
t0 = Process.clock_gettime(Process::CLOCK_MONOTONIC)

1000.times do
  1000.times do
    (1..1000).each do |c|
      counter += 1
      break if c % 500 == 0
    end
  end
end

t1 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
puts "[07] For Break: #{((t1 - t0) * 1000).round(2)} ms"