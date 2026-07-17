-module(bench_05_for_array). -export([main/0]).
sum_list([], Acc) -> Acc;
sum_list([H|T], Acc) -> sum_list(T, Acc + H).
loop(0, _Items, Acc) -> Acc;
loop(N, Items, Acc) -> loop(N - 1, Items, Acc + sum_list(Items, 0)).
main() ->
    Items = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10],
    T0 = erlang:monotonic_time(millisecond),
    _Res = loop(100000, Items, 0),
    T1 = erlang:monotonic_time(millisecond),
    io:format("[05] For Array: ~.2f ms~n", [float(T1 - T0)]).