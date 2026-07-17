-module(main_suite).
-export([main/0]).

fib(0) -> 0;
fib(1) -> 1;
fib(N) -> fib(N-1) + fib(N-2).

loop_lcg(0, State) -> State;
loop_lcg(N, State) ->
    NewState = (State * 1103515245 + 12345) rem 2147483648,
    loop_lcg(N - 1, NewState).

sieve_loop(I, Limit, Sieve) when I * I > Limit -> Sieve;
sieve_loop(I, Limit, Sieve) ->
    case array:get(I, Sieve) of
        true ->
            NewSieve = cross_out(I * I, I, Limit, Sieve),
            sieve_loop(I + 1, Limit, NewSieve);
        false ->
            sieve_loop(I + 1, Limit, Sieve)
    end.

cross_out(J, _Step, Limit, Sieve) when J > Limit -> Sieve;
cross_out(J, Step, Limit, Sieve) ->
    cross_out(J + Step, Step, Limit, array:set(J, false, Sieve)).

count_primes(Limit, Sieve) -> count_primes(0, Limit, Sieve).
count_primes(Acc, 0, _Sieve) -> Acc;
count_primes(Acc, I, Sieve) ->
    case array:get(I, Sieve) of
        true -> count_primes(Acc + 1, I - 1, Sieve);
        false -> count_primes(Acc, I - 1, Sieve)
    end.

main() ->
    % --- 1. FIB(30) ---
    T0 = erlang:monotonic_time(millisecond),
    ResFib = fib(30),
    T1 = erlang:monotonic_time(millisecond),
    io:format("fib(30): ~.2f ms (result=~w)~n", [float(T1 - T0), ResFib]),

    % --- 2. LCG(100M) ---
    T2 = erlang:monotonic_time(millisecond),
    StateRes = loop_lcg(100000000, 1),
    T3 = erlang:monotonic_time(millisecond),
    io:format("lcg(100m): ~.2f ms (result=~w)~n", [float(T3 - T2), StateRes]),

    % --- 3. SIEVE(10M) ---
    Limit = 10000000,
    Sieve0 = array:set(0, false, array:set(1, false, array:new([{default, true}]))),
    T4 = erlang:monotonic_time(millisecond),
    SieveFinal = sieve_loop(2, Limit, Sieve0),
    PrimeCount = count_primes(Limit, SieveFinal),
    T5 = erlang:monotonic_time(millisecond),
    io:format("sieve: ~.2f ms (primes=~w)~n", [float(T5 - T4), PrimeCount]),

    % --- 4. JSON (NO STDLIB) ---
    io:format("json: N/A (Stdlib Penalty Applied)~n").
