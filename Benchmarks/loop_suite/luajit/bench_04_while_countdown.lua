local counter = 0
local a = 1000
local t0 = os.clock()

while a > 0 do
    local b = 1000
    while b > 0 do
        local c = 1000
        while c > 0 do
            counter = counter + 1
            c = c - 1
        end
        b = b - 1
    end
    a = a - 1
end

local t1 = os.clock()
print(string.format("[04] While Down: %.2f ms", (t1 - t0) * 1000))