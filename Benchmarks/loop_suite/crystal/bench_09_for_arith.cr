acc = 0.0
lim = ARGV.size // 100
elapsed = Time.measure do
  (1..1000).each do |a|
    (1..1000).each do |b|
      acc += (a * b) / 1000.0 + (acc.to_i32 & lim).to_f
    end
  end
end
puts "[09] Float Arith: #{elapsed.total_milliseconds} ms (acc=#{acc})"