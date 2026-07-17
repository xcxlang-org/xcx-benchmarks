-module(bench_10_str_concat). -export([main/0]).
loop(0, _Str) -> ok;
loop(N, Str) -> loop(N - 1, Str ++ "a").
main() ->
    T0 = erlang:monotonic_time(millisecond),
    loop(100000, ""),
    T1 = erlang:monotonic_time(millisecond),
    io:format("[10] Str Concat 100k: ~.2f ms~n", [float(T1 - T0)]).