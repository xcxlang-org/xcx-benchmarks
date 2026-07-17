local counter = 0
local t0 = os.clock()

for a = 1, 1000 do
    for b = 1, 1000 do
        for c = 1, 1000 do
            counter = counter + 1
            if c % 500 == 0 then
                break
            end
        end
    end
end

local t1 = os.clock()
print(string.format("[07] For Break: %.2f ms", (t1 - t0) * 1000))