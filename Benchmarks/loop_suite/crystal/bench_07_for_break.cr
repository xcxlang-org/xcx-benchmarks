counter = 0
lim = ARGV.size // 100
elapsed = Time.measure do
  1000.times do
    1000.times do
      (1..1000).each do |c|
        counter += 1 + (counter & lim)
        break if c % 500 == 0
      end
    end
  end
end
puts "[07] For Break: #{elapsed.total_milliseconds} ms (c=#{counter})"