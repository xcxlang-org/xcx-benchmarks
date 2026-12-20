-module(func_arith).
-export([main/0]).

add(A, B) -> (A + B) rem 4294967296.
mul(X, Y) -> (add(X, Y) * 2) rem 4294967296.

loop_cross(0, Acc) -> Acc;
loop_cross(N, Acc) -> loop_cross(N - 1, mul(Acc, 1) rem 4294967296).

loop_inline(0, Acc) -> Acc;
loop_inline(N, Acc) -> loop_inline(N - 1, ((Acc + 1) * 2) rem 4294967296).

alloc_loop(0, Arr, _I) -> Arr;
alloc_loop(N, Arr, I) ->
    alloc_loop(N - 1, array:set(2 * I + 1, I * 2, array:set(2 * I, I, Arr)), I + 1).

sum_loop(I, N, _Arr, Total) when I >= N -> Total;
sum_loop(I, N, Arr, Total) ->
    sum_loop(I + 1, N, Arr, Total + array:get(2 * I, Arr) + array:get(2 * I + 1, Arr)).

main() ->
    N = 1000000,

    T1 = erlang:monotonic_time(millisecond),
    Res1 = loop_cross(N, 0),
    T2 = erlang:monotonic_time(millisecond),
    PA = if Res1 >= 2147483648 -> Res1 - 4294967296; true -> Res1 end,
    io:format("cross_func 1M: ~w ms (acc=~w)~n", [T2 - T1, PA]),

    T3 = erlang:monotonic_time(millisecond),
    Res2 = loop_inline(N, 0),
    T4 = erlang:monotonic_time(millisecond),
    PA2 = if Res2 >= 2147483648 -> Res2 - 4294967296; true -> Res2 end,
    io:format("inline_arith 1M: ~w ms (acc2=~w)~n", [T4 - T3, PA2]),

    T5 = erlang:monotonic_time(millisecond),
    Arr = alloc_loop(N, array:new(), 0),
    Total = sum_loop(0, N, Arr, 0),
    T6 = erlang:monotonic_time(millisecond),
    io:format("array_alloc_1m: ~w ms (sum=~w)~n", [T6 - T5, Total]).