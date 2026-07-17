local items = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10}
local counter = 0
local t0 = os.clock()

for x = 1, 100000 do
    for _, el in ipairs(items) do
        counter = counter + el
    end
end

local t1 = os.clock()
print(string.format("[05] For Array: %.2f ms", (t1 - t0) * 1000))