counter = 0
lim = ARGV.size // 100
elapsed = Time.measure do
  (0..998).step(2) do
    (0..998).step(2) do
      (0..998).step(2) do
        counter += 1 + (counter & lim)
      end
    end
  end
end
puts "[02] For Step: #{elapsed.total_milliseconds} ms (c=#{counter})"