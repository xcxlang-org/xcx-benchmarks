local counter = 0
local t0 = os.clock()

for a = 1, 1000 do
    for b = 1, 1000 do
        for c = 1, 1000 do
            repeat
                if c % 2 == 0 then
                    break
                end
                counter = counter + 1
            until true
        end
    end
end

local t1 = os.clock()
print(string.format("[08] For Continue: %.2f ms", (t1 - t0) * 1000))