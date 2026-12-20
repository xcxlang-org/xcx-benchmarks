-module(main_suite_ffi).
-export([monotonic_ns/0, new_sieve/1, get_sieve/2, set_sieve/3, count_sieve/2]).

%% Returns current monotonic time in nanoseconds for sub-ms precision.
monotonic_ns() ->
    erlang:monotonic_time(nanosecond).

%% Allocates a functional array defaulting to true for sieve prime tracking.
new_sieve(_Limit) ->
    Sieve = array:new([{default, true}]),
    Sieve2 = array:set(0, false, Sieve),
    array:set(1, false, Sieve2).

get_sieve(I, Sieve) ->
    array:get(I, Sieve).

set_sieve(I, Val, Sieve) ->
    array:set(I, Val, Sieve).

count_sieve(Limit, Sieve) ->
    count_primes(0, Limit, Sieve).

count_primes(Acc, 0, _Sieve) -> Acc;
count_primes(Acc, I, Sieve) ->
    case array:get(I, Sieve) of
        true -> count_primes(Acc + 1, I - 1, Sieve);
        false -> count_primes(Acc, I - 1, Sieve)
    end.
