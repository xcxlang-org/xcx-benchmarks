import gleam/float
import gleam/int
import gleam/io
import gleam/set

@external(erlang, "loop_suite_ffi", "monotonic_ns")
pub fn monotonic_ns() -> Int

fn fold_func(acc: Int, member: Int) -> Int {
  acc + member
}

fn loop_x(x: Int, pool: set.Set(Int), counter: Int) -> Int {
  case x >= 100_000 {
    True -> counter
    False -> {
      let next_counter = set.fold(pool, counter, fold_func)
      loop_x(x + 1, pool, next_counter)
    }
  }
}

pub fn main() {
  let pool = set.from_list([1, 2, 3, 4, 5, 6, 7, 8, 9, 10])
  let t0 = monotonic_ns()
  let counter = loop_x(0, pool, 0)
  let t1 = monotonic_ns()
  let ms = int.to_float(t1 - t0) /. 1_000_000.0
  io.print(
    "[06] For Set: "
    <> float.to_string(ms)
    <> " ms (c="
    <> int.to_string(counter)
    <> ")\n",
  )
}
