-module(bench_01_for_nested). -export([main/0]).
loop1(0, Acc) -> Acc;
loop1(N, Acc) -> loop1(N - 1, loop2(1000, Acc)).
loop2(0, Acc) -> Acc;
loop2(N, Acc) -> loop2(N - 1, loop3(1000, Acc)).
loop3(0, Acc) -> Acc;
loop3(N, Acc) -> loop3(N - 1, Acc + 1).
main() ->
    T0 = erlang:monotonic_time(millisecond),
    _Res = loop1(1000, 0),
    T1 = erlang:monotonic_time(millisecond),
    io:format("[01] Triple For: ~.2f ms~n", [float(T1 - T0)]).