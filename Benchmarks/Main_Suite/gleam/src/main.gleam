import gleam/int
import gleam/io
import gleam/string

// --- FFI functions ---

@external(erlang, "main_suite_ffi", "monotonic_ns")
fn monotonic_ns() -> Int

// Abstract array type for Sieve
type ErlangArray

@external(erlang, "main_suite_ffi", "new_sieve")
fn new_sieve(limit: Int) -> ErlangArray

@external(erlang, "main_suite_ffi", "get_sieve")
fn get_sieve(i: Int, sieve: ErlangArray) -> Bool

@external(erlang, "main_suite_ffi", "set_sieve")
fn set_sieve(i: Int, val: Bool, sieve: ErlangArray) -> ErlangArray

@external(erlang, "main_suite_ffi", "count_sieve")
fn count_sieve(limit: Int, sieve: ErlangArray) -> Int

const limit = 10_000_000

// Format nanoseconds as "X.XX ms" (2 decimal places for main suite)
fn ns_to_ms_str(ns: Int) -> String {
  let ms_int = ns / 1_000_000
  // fractional part to 2 decimal places: 10,000 ns = 0.01 ms
  let frac = { ns % 1_000_000 } / 10_000
  let frac_str = int.to_string(frac)
  let padded = string.pad_start(frac_str, 2, "0")
  int.to_string(ms_int) <> "." <> padded
}

// --- 1. FIB(30) ---
fn fib(n: Int) -> Int {
  case n <= 1 {
    True -> n
    False -> fib(n - 1) + fib(n - 2)
  }
}

fn bench_fib() -> Nil {
  let t0 = monotonic_ns()
  let res = fib(30)
  let elapsed = monotonic_ns() - t0
  io.println(
    "fib(30): "
    <> ns_to_ms_str(elapsed)
    <> " ms (result="
    <> int.to_string(res)
    <> ")",
  )
}

// --- 2. LCG(100M) ---
fn lcg_loop(remaining: Int, state: Int, sink: Int) -> #(Int, Int) {
  case remaining <= 0 {
    True -> #(state, sink)
    False -> {
      let next_state = { state * 1_103_515_245 + 12_345 } % 2_147_483_648
      let next_sink = { sink + next_state } % 2_147_483_648
      lcg_loop(remaining - 1, next_state, next_sink)
    }
  }
}

fn bench_lcg() -> Nil {
  let t0 = monotonic_ns()
  let #(res, sink) = lcg_loop(100_000_000, 1, 0)
  let elapsed = monotonic_ns() - t0
  io.println(
    "lcg(100m): "
    <> ns_to_ms_str(elapsed)
    <> " ms (result="
    <> int.to_string(res)
    <> ", sink="
    <> int.to_string(sink)
    <> ")",
  )
}

// --- 3. SIEVE(10M) ---
fn sieve_loop(i: Int, max_i: Int, sieve: ErlangArray) -> ErlangArray {
  case i > max_i {
    True -> sieve
    False -> {
      case get_sieve(i, sieve) {
        True -> {
          let updated = cross_out({ i * i }, i, limit, sieve)
          sieve_loop(i + 1, max_i, updated)
        }
        False -> sieve_loop(i + 1, max_i, sieve)
      }
    }
  }
}

fn cross_out(j: Int, step: Int, limit: Int, sieve: ErlangArray) -> ErlangArray {
  case j > limit {
    True -> sieve
    False -> {
      let updated = set_sieve(j, False, sieve)
      cross_out(j + step, step, limit, updated)
    }
  }
}

fn bench_sieve() -> Nil {
  let initial_sieve = new_sieve(limit)
  let t0 = monotonic_ns()
  // Max i factor is floor(sqrt(10M)) = 3162
  let final_sieve = sieve_loop(2, 3162, initial_sieve)
  let count = count_sieve(limit, final_sieve)
  let elapsed = monotonic_ns() - t0
  io.println(
    "sieve: "
    <> ns_to_ms_str(elapsed)
    <> " ms (primes="
    <> int.to_string(count)
    <> ")",
  )
}

pub fn main() {
  bench_fib()
  bench_lcg()
  bench_sieve()
  // --- 4. JSON (NO STDLIB) ---
  io.println("json: N/A (Stdlib Penalty Applied)")
}
