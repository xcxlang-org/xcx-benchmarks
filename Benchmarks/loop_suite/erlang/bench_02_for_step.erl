-module(bench_02_for_step). -export([main/0]).
loop(0, Acc) -> Acc;
loop(N, Acc) -> loop(N - 2, loop2(998, Acc)).
loop2(0, Acc) -> Acc;
loop2(N, Acc) -> loop2(N - 2, loop3(998, Acc)).
loop3(0, Acc) -> Acc;
loop3(N, Acc) -> loop3(N - 2, Acc + 1).
main() ->
    T0 = erlang:monotonic_time(millisecond),
    _Res = loop(998, 0),
    T1 = erlang:monotonic_time(millisecond),
    io:format("[02] For Step: ~.2f ms~n", [float(T1 - T0)]).