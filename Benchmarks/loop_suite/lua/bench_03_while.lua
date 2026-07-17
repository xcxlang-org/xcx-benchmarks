local counter = 0
local a = 0
local t0 = os.clock()

while a < 1000 do
    local b = 0
    while b < 1000 do
        local c = 0
        while c < 1000 do
            counter = counter + 1
            c = c + 1
        end
        b = b + 1
    end
    a = a + 1
end

local t1 = os.clock()
print(string.format("[03] While Up: %.2f ms", (t1 - t0) * 1000))