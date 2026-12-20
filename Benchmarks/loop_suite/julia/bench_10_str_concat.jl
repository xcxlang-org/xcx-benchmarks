using Printf

global_iters = 100000

function run_concat(iters::Int)::String
    s = ""
    for i in 1:iters
        s *= "a"
    end
    return s
end

function main()
    t0 = time_ns()
    s = run_concat(global_iters)
    ms = (time_ns() - t0) / 1_000_000.0
    @printf("[10] Str Concat 100k: %.2f ms (len=%d)\n", ms, length(s))
end

main()
