using Printf

global_limit = 1000

function run_continue(limit::Int)::Int
    counter = 0
    for a in 1:limit
        for b in 1:limit
            for c in 1:limit
                if c % 2 == 0
                    continue
                end
                counter += 1
                Base.donotdelete(counter)
            end
        end
    end
    return counter
end

function main()
    t0 = time_ns()
    counter = run_continue(global_limit)
    ms = (time_ns() - t0) / 1_000_000.0
    @printf("[08] For Continue: %.2f ms (c=%d)\n", ms, counter)
end

main()
