-module(func_arith_ffi).
-export([monotonic_ns/0]).

%% Returns current monotonic time in nanoseconds for sub-ms precision.
monotonic_ns() ->
    erlang:monotonic_time(nanosecond).
