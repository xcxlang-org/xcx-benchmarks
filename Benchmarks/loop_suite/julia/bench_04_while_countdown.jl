using Printf

global_limit = 1000

function run_while_down(limit::Int)::Int
    counter = 0
    a = limit
    while a > 0
        b = limit
        while b > 0
            c = limit
            while c > 0
                counter += 1
                Base.donotdelete(counter)
                c -= 1
            end
            b -= 1
        end
        a -= 1
    end
    return counter
end

function main()
    t0 = time_ns()
    counter = run_while_down(global_limit)
    ms = (time_ns() - t0) / 1_000_000.0
    @printf("[04] While Down: %.2f ms (c=%d)\n", ms, counter)
end

main()
