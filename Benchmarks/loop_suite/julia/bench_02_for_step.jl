using Printf

global_limit = 999

function run_step(limit::Int)::Int
    counter = 0
    for a in 0:2:limit-1
        for b in 0:2:limit-1
            for c in 0:2:limit-1
                counter += 1
                Base.donotdelete(counter)
            end
        end
    end
    return counter
end

function main()
    t0 = time_ns()
    counter = run_step(global_limit)
    ms = (time_ns() - t0) / 1_000_000.0
    @printf("[02] For Step: %.2f ms (c=%d)\n", ms, counter)
end

main()
