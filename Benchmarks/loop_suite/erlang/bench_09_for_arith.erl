-module(bench_09_for_arith). -export([main/0]).
loop2(_A, 1001, Acc) -> Acc;
loop2(A, B, Acc) -> loop2(A, B + 1, Acc + (A * B) / 1000.0).
loop1(1001, Acc) -> Acc;
loop1(A, Acc) -> loop1(A + 1, loop2(A, 1, Acc)).
main() ->
    T0 = erlang:monotonic_time(millisecond),
    Res = loop1(1, 0.0),
    T1 = erlang:monotonic_time(millisecond),
    io:format("[09] Float Arith: ~.2f ms (acc=~.2f)~n", [float(T1 - T0), Res]).