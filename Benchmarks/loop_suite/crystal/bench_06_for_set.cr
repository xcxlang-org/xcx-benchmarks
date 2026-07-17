pool = Set{1, 2, 3, 4, 5, 6, 7, 8, 9, 10}
counter = 0
lim = ARGV.size // 100
elapsed = Time.measure do
  100000.times do
    pool.each do |el|
      counter += el + (counter & lim)
    end
  end
end
puts "[06] For Set: #{elapsed.total_milliseconds} ms (c=#{counter})"