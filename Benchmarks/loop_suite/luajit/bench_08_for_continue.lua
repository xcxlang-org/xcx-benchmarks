local counter = 0
local t0 = os.clock()

for a = 1, 1000 do
    for b = 1, 1000 do
        for c = 1, 1000 do
            if c % 2 == 0 then
                goto continue
            end
            counter = counter + 1
            ::continue::
        end
    end
end

local t1 = os.clock()
print(string.format("[08] For Continue: %.2f ms", (t1 - t0) * 1000))