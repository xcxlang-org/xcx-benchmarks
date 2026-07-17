-module(bench_06_for_set). -export([main/0]).
sum_set(Set, Acc) -> sets:fold(fun(X, Sum) -> X + Sum end, Acc, Set).
loop(0, _Pool, Acc) -> Acc;
loop(N, Pool, Acc) -> loop(N - 1, Pool, Acc + sum_set(Pool, 0)).
main() ->
    Pool = sets:from_list([1, 2, 3, 4, 5, 6, 7, 8, 9, 10]),
    T0 = erlang:monotonic_time(millisecond),
    _Res = loop(100000, Pool, 0),
    T1 = erlang:monotonic_time(millisecond),
    io:format("[06] For Set: ~.2f ms~n", [float(T1 - T0)]).