local pool = {}
for i = 1, 10 do pool[i] = true end
local counter = 0
local t0 = os.clock()

for x = 1, 100000 do
    for el, _ in pairs(pool) do
        counter = counter + el
    end
end

local t1 = os.clock()
print(string.format("[06] For Set: %.2f ms", (t1 - t0) * 1000))