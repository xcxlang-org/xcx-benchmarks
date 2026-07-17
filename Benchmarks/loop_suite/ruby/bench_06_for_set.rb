pool = Set.new((1..10).to_a)
counter = 0
t0 = Process.clock_gettime(Process::CLOCK_MONOTONIC)

100000.times do
  pool.each do |el|
    counter += el
  end
end

t1 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
puts "[06] For Set: #{((t1 - t0) * 1000).round(2)} ms"