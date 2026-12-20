local function add(a, b)
    return (a + b) % 4294967296
end

local function mul(x, y)
    return (add(x, y) * 2) % 4294967296
end

local n = 1000000

-- --- 1. CROSS_FUNC 1M ---
local acc = 0
local t1 = os.clock()
for i = 1, n do
    acc = mul(acc, 1) % 4294967296
end
local cross_elapsed = (os.clock() - t1) * 1000
local print_acc = acc >= 2147483648 and (acc - 4294967296) or acc
print(string.format("cross_func 1M: %.0f ms (acc=%d)", cross_elapsed, print_acc))

-- --- 2. INLINE_ARITH 1M ---
local acc2 = 0
local t2 = os.clock()
for i = 1, n do
    acc2 = ((acc2 + 1) * 2) % 4294967296
end
local inline_elapsed = (os.clock() - t2) * 1000
local print_acc2 = acc2 >= 2147483648 and (acc2 - 4294967296) or acc2
print(string.format("inline_arith 1M: %.0f ms (acc2=%d)", inline_elapsed, print_acc2))

-- --- 3. ARRAY ALLOC & TRAVERSE 1M ---
local t3 = os.clock()
local arr = {}
for i = 0, n - 1 do
    arr[#arr + 1] = i
    arr[#arr + 1] = i * 2
end
local total = 0
for i = 0, n - 1 do
    total = total + arr[2 * i + 1] + arr[2 * i + 2]
end
local t4 = os.clock()
local alloc_elapsed = (t4 - t3) * 1000
print(string.format("array_alloc_1m: %.0f ms (sum=%d)", alloc_elapsed, total))