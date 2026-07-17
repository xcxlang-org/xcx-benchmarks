counter = 0
lim = ARGV.size // 100
a = 1000
elapsed = Time.measure do
  while a > 0
    b = 1000
    while b > 0
      c = 1000
      while c > 0
        counter += 1 + (counter & lim)
        c -= 1 + (c & lim)
      end
      b -= 1
    end
    a -= 1
  end
end
puts "[04] While Down: #{elapsed.total_milliseconds} ms (c=#{counter})"