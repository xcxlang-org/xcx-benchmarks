-module(bench_10_str_concat). -export([main/0]).
loop(0, Str) -> Str;
loop(N, Str) -> loop(N - 1, Str ++ "a").
main() ->
    T0 = erlang:monotonic_time(millisecond),
    FinalStr = loop(100000, ""),
    T1 = erlang:monotonic_time(millisecond),
    io:format("[10] Str Concat 100k: ~.2f ms (len=~w)~n", [float(T1 - T0), string:length(FinalStr)]).
