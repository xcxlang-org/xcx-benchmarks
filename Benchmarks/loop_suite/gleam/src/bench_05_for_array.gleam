import gleam/float
import gleam/int
import gleam/io

@external(erlang, "loop_suite_ffi", "monotonic_ns")
pub fn monotonic_ns() -> Int

fn sum_list(items: List(Int), counter: Int) -> Int {
  case items {
    [] -> counter
    [first, ..rest] -> sum_list(rest, counter + first)
  }
}

fn loop_x(x: Int, items: List(Int), counter: Int) -> Int {
  case x >= 100_000 {
    True -> counter
    False -> {
      let next_counter = sum_list(items, counter)
      loop_x(x + 1, items, next_counter)
    }
  }
}

pub fn main() {
  let items = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
  let t0 = monotonic_ns()
  let counter = loop_x(0, items, 0)
  let t1 = monotonic_ns()
  let ms = int.to_float(t1 - t0) /. 1_000_000.0
  io.print(
    "[05] For Array: "
    <> float.to_string(ms)
    <> " ms (c="
    <> int.to_string(counter)
    <> ")\n",
  )
}
