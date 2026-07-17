local counter = 0
local t0 = os.clock()

for a = 0, 998, 2 do
    for b = 0, 998, 2 do
        for c = 0, 998, 2 do
            counter = counter + 1
        end
    end
end

local t1 = os.clock()
print(string.format("[02] For Step: %.2f ms", (t1 - t0) * 1000))