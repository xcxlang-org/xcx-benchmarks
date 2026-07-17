items = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
counter = 0
t0 = Process.clock_gettime(Process::CLOCK_MONOTONIC)

100000.times do
  items.each do |el|
    counter += el
  end
end

t1 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
puts "[05] For Array: #{((t1 - t0) * 1000).round(2)} ms"