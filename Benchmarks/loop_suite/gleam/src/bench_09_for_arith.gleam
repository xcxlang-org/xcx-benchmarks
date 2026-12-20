import gleam/float
import gleam/int
import gleam/io

@external(erlang, "loop_suite_ffi", "monotonic_ns")
pub fn monotonic_ns() -> Int

fn loop_b(b: Int, a: Int, acc: Float) -> Float {
  case b > 1000 {
    True -> acc
    False -> {
      let val = int.to_float(a * b) /. 1000.0
      loop_b(b + 1, a, acc +. val)
    }
  }
}

fn loop_a(a: Int, acc: Float) -> Float {
  case a > 1000 {
    True -> acc
    False -> {
      let next_acc = loop_b(1, a, acc)
      loop_a(a + 1, next_acc)
    }
  }
}

pub fn main() {
  let t0 = monotonic_ns()
  let acc = loop_a(1, 0.0)
  let t1 = monotonic_ns()
  let ms = int.to_float(t1 - t0) /. 1_000_000.0
  io.print(
    "[09] Float Arith: "
    <> float.to_string(ms)
    <> " ms (acc="
    <> float.to_string(acc)
    <> ")\n",
  )
}
