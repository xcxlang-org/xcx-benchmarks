s = ""
t0 = Process.clock_gettime(Process::CLOCK_MONOTONIC)

100000.times do
  s += "a"
end

t1 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
puts "[10] Str Concat 100k: #{((t1 - t0) * 1000).round(2)} ms (len=#{s.length})"