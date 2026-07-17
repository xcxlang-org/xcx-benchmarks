s = ""
lim = ARGV.size // 100
elapsed = Time.measure do
  100000.times do
    s += "a"
  end
end
puts "[10] Str Concat 100k: #{elapsed.total_milliseconds} ms (len=#{s.size})"