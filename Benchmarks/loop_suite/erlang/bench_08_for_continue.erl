-module(bench_08_for_continue). -export([main/0]).
loop1(0, Acc) -> Acc;
loop1(N, Acc) -> loop1(N - 1, loop2(1000, Acc)).
loop2(0, Acc) -> Acc;
loop2(N, Acc) -> loop2(N - 1, loop3(1, Acc)).
loop3(1001, Acc) -> Acc;
loop3(C, Acc) -> 
    case C rem 2 of 
        0 -> loop3(C + 1, Acc); % Continue
        _ -> loop3(C + 1, Acc + 1)
    end.
main() ->
    T0 = erlang:monotonic_time(millisecond),
    _Res = loop1(1000, 0),
    T1 = erlang:monotonic_time(millisecond),
    io:format("[08] For Continue: ~.2f ms~n", [float(T1 - T0)]).