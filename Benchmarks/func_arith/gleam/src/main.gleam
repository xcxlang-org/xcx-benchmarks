import gleam/int
import gleam/io
import gleam/string

// Sub-millisecond timer via Erlang FFI — returns nanoseconds.
@external(erlang, "func_arith_ffi", "monotonic_ns")
fn monotonic_ns() -> Int

// Flat growable array backed by OTP's `array` module (auto-extends on set).
type XcxArray

@external(erlang, "array", "new")
fn arr_new() -> XcxArray

@external(erlang, "array", "set")
fn arr_set(index: Int, value: Int, arr: XcxArray) -> XcxArray

@external(erlang, "array", "get")
fn arr_get(index: Int, arr: XcxArray) -> Int

const n = 1_000_000

const mod = 4_294_967_296

// Module-level functions prevent BEAM from constant-folding the result.
fn f_add(a: Int, b: Int) -> Int {
  { a + b } % mod
}

fn f_mul(x: Int, y: Int) -> Int {
  { f_add(x, y) * 2 } % mod
}

// Format nanoseconds as "X.XXX ms"
fn ns_to_ms_str(ns: Int) -> String {
  let ms_int = ns / 1_000_000
  let frac = { ns % 1_000_000 } / 1000
  let frac_str = int.to_string(frac)
  let padded = string.pad_start(frac_str, 3, "0")
  int.to_string(ms_int) <> "." <> padded
}

// --- Benchmarks ---

fn bench_cross_func() -> Nil {
  let t0 = monotonic_ns()
  let acc = do_cross(0, n)
  let elapsed = monotonic_ns() - t0
  let print_acc = case acc >= 2_147_483_648 {
    True -> acc - mod
    False -> acc
  }
  io.println(
    "cross_func 1M: "
    <> ns_to_ms_str(elapsed)
    <> " ms (acc="
    <> int.to_string(print_acc)
    <> ")",
  )
}

fn do_cross(acc: Int, remaining: Int) -> Int {
  case remaining <= 0 {
    True -> acc
    False -> do_cross(f_mul(acc, 1) % mod, remaining - 1)
  }
}

fn bench_inline_arith() -> Nil {
  let t0 = monotonic_ns()
  let acc2 = do_inline(0, n)
  let elapsed = monotonic_ns() - t0
  let print_acc2 = case acc2 >= 2_147_483_648 {
    True -> acc2 - mod
    False -> acc2
  }
  io.println(
    "inline_arith 1M: "
    <> ns_to_ms_str(elapsed)
    <> " ms (acc2="
    <> int.to_string(print_acc2)
    <> ")",
  )
}

fn do_inline(acc: Int, remaining: Int) -> Int {
  case remaining <= 0 {
    True -> acc
    False -> do_inline({ { acc + 1 } * 2 } % mod, remaining - 1)
  }
}

fn bench_array_alloc() -> Nil {
  let t0 = monotonic_ns()
  let arr = build_flat(0, n, arr_new())
  let total = sum_flat(0, n, arr, 0)
  let elapsed = monotonic_ns() - t0
  io.println(
    "array_alloc_1m: "
    <> ns_to_ms_str(elapsed)
    <> " ms (sum="
    <> int.to_string(total)
    <> ")",
  )
}

fn build_flat(i: Int, limit: Int, arr: XcxArray) -> XcxArray {
  case i >= limit {
    True -> arr
    False ->
      build_flat(i + 1, limit, arr_set(2 * i + 1, i * 2, arr_set(2 * i, i, arr)))
  }
}

fn sum_flat(i: Int, limit: Int, arr: XcxArray, acc: Int) -> Int {
  case i >= limit {
    True -> acc
    False ->
      sum_flat(
        i + 1,
        limit,
        arr,
        acc + arr_get(2 * i, arr) + arr_get(2 * i + 1, arr),
      )
  }
}

pub fn main() {
  bench_cross_func()
  bench_inline_arith()
  bench_array_alloc()
}
