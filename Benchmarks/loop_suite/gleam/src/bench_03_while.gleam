import gleam/float
import gleam/int
import gleam/io

@external(erlang, "loop_suite_ffi", "monotonic_ns")
pub fn monotonic_ns() -> Int

fn loop_c(c: Int, limit: Int, acc: Int) -> Int {
  case c < limit {
    True -> loop_c(c + 1, limit, acc + 1)
    False -> acc
  }
}

fn loop_b(b: Int, limit: Int, acc: Int) -> Int {
  case b < limit {
    True -> {
      let next_acc = loop_c(0, limit, acc)
      loop_b(b + 1, limit, next_acc)
    }
    False -> acc
  }
}

fn loop_a(a: Int, limit: Int, acc: Int) -> Int {
  case a < limit {
    True -> {
      let next_acc = loop_b(0, limit, acc)
      loop_a(a + 1, limit, next_acc)
    }
    False -> acc
  }
}

pub fn main() {
  let t0 = monotonic_ns()
  let counter = loop_a(0, 1000, 0)
  let t1 = monotonic_ns()
  let ms = int.to_float(t1 - t0) /. 1_000_000.0
  io.print(
    "[03] While Up: "
    <> float.to_string(ms)
    <> " ms (c="
    <> int.to_string(counter)
    <> ")\n",
  )
}
