using Printf

global_iters = 100000

function run_set(iters::Int, pool::Set{Int})::Int
    counter = 0
    for x in 1:iters
        for el in pool
            counter += el
        end
    end
    return counter
end

function main()
    pool = Set(1:10)
    t0 = time_ns()
    counter = run_set(global_iters, pool)
    ms = (time_ns() - t0) / 1_000_000.0
    @printf("[06] For Set: %.2f ms (c=%d)\n", ms, counter)
end

main()
