import gleam/float
import gleam/int
import gleam/io

@external(erlang, "loop_suite_ffi", "monotonic_ns")
pub fn monotonic_ns() -> Int

fn loop_c(c: Int, acc: Int) -> Int {
  case c >= 999 {
    True -> acc
    False -> loop_c(c + 2, acc + 1)
  }
}

fn loop_b(b: Int, acc: Int) -> Int {
  case b >= 999 {
    True -> acc
    False -> {
      let next_acc = loop_c(0, acc)
      loop_b(b + 2, next_acc)
    }
  }
}

fn loop_a(a: Int, acc: Int) -> Int {
  case a >= 999 {
    True -> acc
    False -> {
      let next_acc = loop_b(0, acc)
      loop_a(a + 2, next_acc)
    }
  }
}

pub fn main() {
  let t0 = monotonic_ns()
  let counter = loop_a(0, 0)
  let t1 = monotonic_ns()
  let ms = int.to_float(t1 - t0) /. 1_000_000.0
  io.print(
    "[02] For Step: "
    <> float.to_string(ms)
    <> " ms (c="
    <> int.to_string(counter)
    <> ")\n",
  )
}
