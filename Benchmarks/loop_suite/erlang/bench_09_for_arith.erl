-module(bench_09_for_arith). -export([main/0]).
loop1(1001, _B, Acc) -> Acc;
loop1(A, B, Acc) -> loop1(A + 1, 1, Acc).
loop2(A, 1001, Acc) -> loop1(A + 1, 1, Acc);
loop2(A, B, Acc) -> loop2(A, B + 1, Acc + (A * B) / 1000.0).
main() ->
    T0 = erlang:monotonic_time(millisecond),
    _Res = loop2(1, 1, 0.0),
    T1 = erlang:monotonic_time(millisecond),
    io:format("[09] Float Arith: ~.2f ms~n", [float(T1 - T0)]).