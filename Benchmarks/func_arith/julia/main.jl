using Printf

const MOD = Int64(4294967296)
const N   = 1_000_000

function f_add(a::Int64, b::Int64)::Int64
    return (a + b) % MOD
end

function f_mul(x::Int64, y::Int64)::Int64
    return (f_add(x, y) * 2) % MOD
end

function main()
    # --- 1. CROSS_FUNC 1M ---
    acc = Int64(0)
    t0 = time_ns()
    for _ in 1:N
        acc = f_mul(acc, Int64(1)) % MOD
    end
    cross_ms = (time_ns() - t0) / 1_000_000.0
    print_acc = acc >= Int64(2147483648) ? acc - MOD : acc
    @printf("cross_func 1M: %.3f ms (acc=%d)\n", cross_ms, print_acc)

    # --- 2. INLINE_ARITH 1M ---
    acc2 = Int64(0)
    t1 = time_ns()
    for _ in 1:N
        acc2 = ((acc2 + Int64(1)) * Int64(2)) % MOD
    end
    inline_ms = (time_ns() - t1) / 1_000_000.0
    print_acc2 = acc2 >= Int64(2147483648) ? acc2 - MOD : acc2
    @printf("inline_arith 1M: %.3f ms (acc2=%d)\n", inline_ms, print_acc2)

    # --- 3. ARRAY ALLOC & TRAVERSE 1M ---
    t2 = time_ns()
    arr = Int64[]
    for i in 0:N-1
        push!(arr, i)
        push!(arr, 2 * i)
    end
    total = Int64(0)
    for i in 0:N-1
        total += arr[2*i + 1] + arr[2*i + 2]
    end
    alloc_ms = (time_ns() - t2) / 1_000_000.0
    @printf("array_alloc_1m: %.3f ms (sum=%d)\n", alloc_ms, total)
end

main()
