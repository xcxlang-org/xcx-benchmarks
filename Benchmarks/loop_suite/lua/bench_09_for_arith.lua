local acc = 0.0
local t0 = os.clock()

for a = 1, 1000 do
    for b = 1, 1000 do
        acc = acc + (a * b) / 1000.0
    end
end

local t1 = os.clock()
print(string.format("[09] Float Arith: %.2f ms", (t1 - t0) * 1000))