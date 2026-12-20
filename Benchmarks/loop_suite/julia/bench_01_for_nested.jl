using Printf

global_limit = 1000

function run_nested(limit::Int)::Int
    counter = 0
    for a in 1:limit
        for b in 1:limit
            for c in 1:limit
                counter += 1
                Base.donotdelete(counter)
            end
        end
    end
    return counter
end

function main()
    t0 = time_ns()
    counter = run_nested(global_limit)
    ms = (time_ns() - t0) / 1_000_000.0
    @printf("[01] Triple For: %.2f ms (c=%d)\n", ms, counter)
end

main()
