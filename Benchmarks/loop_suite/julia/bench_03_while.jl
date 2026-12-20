using Printf

global_limit = 1000

function run_while(limit::Int)::Int
    counter = 0
    a = 0
    while a < limit
        b = 0
        while b < limit
            c = 0
            while c < limit
                counter += 1
                Base.donotdelete(counter)
                c += 1
            end
            b += 1
        end
        a += 1
    end
    return counter
end

function main()
    t0 = time_ns()
    counter = run_while(global_limit)
    ms = (time_ns() - t0) / 1_000_000.0
    @printf("[03] While Up: %.2f ms (c=%d)\n", ms, counter)
end

main()
