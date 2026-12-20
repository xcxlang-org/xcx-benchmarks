using Printf

global_iters = 100000

function run_array(iters::Int, items::Vector{Int})::Int
    counter = 0
    for x in 1:iters
        for el in items
            counter += el
        end
    end
    return counter
end

function main()
    items = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
    t0 = time_ns()
    counter = run_array(global_iters, items)
    ms = (time_ns() - t0) / 1_000_000.0
    @printf("[05] For Array: %.2f ms (c=%d)\n", ms, counter)
end

main()
