counter = 0
lim = ARGV.size // 100
lim = ARGV.size // 100
elapsed = Time.measure do
  1000.times do
    1000.times do
      1000.times do
        counter += 1 + (counter & lim)
      end
    end
  end
end
puts "[01] Triple For: #{elapsed.total_milliseconds} ms (c=#{counter})"