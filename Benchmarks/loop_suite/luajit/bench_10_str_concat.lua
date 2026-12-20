local s = ""
local t0 = os.clock()

for i = 1, 100000 do
    s = s .. "a"
end

local t1 = os.clock()
print(string.format("[10] Str Concat 100k: %.2f ms (len=%d)", (t1 - t0) * 1000, #s))