counter = 0
a = 0
lim = ARGV.size // 100
elapsed = Time.measure do
  while a < 1000
    b = 0
    while b < 1000
      c = 0
      while c < 1000
        counter += 1 + (counter & lim)
        c += 1 + (c & lim)
      end
      b += 1
    end
    a += 1
  end
end
puts "[03] While Up: #{elapsed.total_milliseconds} ms (c=#{counter})"