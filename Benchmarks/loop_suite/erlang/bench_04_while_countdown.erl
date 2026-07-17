-module(bench_04_while_countdown). -export([main/0]).
loop1(0, Acc) -> Acc;
loop1(A, Acc) -> loop1(A - 1, loop2(1000, Acc)).
loop2(0, Acc) -> Acc;
loop2(B, Acc) -> loop2(B - 1, loop3(1000, Acc)).
loop3(0, Acc) -> Acc;
loop3(C, Acc) -> loop3(C - 1, Acc + 1).
main() ->
    T0 = erlang:monotonic_time(millisecond),
    _Res = loop1(1000, 0),
    T1 = erlang:monotonic_time(millisecond),
    io:format("[04] While Down: ~.2f ms~n", [float(T1 - T0)]).