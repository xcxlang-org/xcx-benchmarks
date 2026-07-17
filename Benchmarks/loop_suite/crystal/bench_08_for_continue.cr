counter = 0
lim = ARGV.size // 100
elapsed = Time.measure do
  1000.times do
    1000.times do
      (1..1000).each do |c|
        next if c % 2 == 0
        counter += 1 + (counter & lim)
      end
    end
  end
end
puts "[08] For Continue: #{elapsed.total_milliseconds} ms (c=#{counter})"