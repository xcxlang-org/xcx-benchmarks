using Printf

global_limit = 1000

function run_arith(limit::Int)::Float64
    acc = 0.0
    for a in 1:limit
        for b in 1:limit
            acc += (a * b) / 1000.0
        end
    end
    return acc
end

function main()
    t0 = time_ns()
    acc = run_arith(global_limit)
    ms = (time_ns() - t0) / 1_000_000.0
    @printf("[09] Float Arith: %.2f ms (acc=%.2f)\n", ms, acc)
end

main()
