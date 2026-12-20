import gleam/float
import gleam/int
import gleam/io

@external(erlang, "loop_suite_ffi", "monotonic_ns")
pub fn monotonic_ns() -> Int

fn loop_c(c: Int, acc: Int) -> Int {
  case c > 1000 {
    True -> acc
    False -> {
      let next_acc = acc + 1
      case c % 500 == 0 {
        True -> next_acc
        False -> loop_c(c + 1, next_acc)
      }
    }
  }
}

fn loop_b(b: Int, acc: Int) -> Int {
  case b > 1000 {
    True -> acc
    False -> {
      let next_acc = loop_c(1, acc)
      loop_b(b + 1, next_acc)
    }
  }
}

fn loop_a(a: Int, acc: Int) -> Int {
  case a > 1000 {
    True -> acc
    False -> {
      let next_acc = loop_b(1, acc)
      loop_a(a + 1, next_acc)
    }
  }
}

pub fn main() {
  let t0 = monotonic_ns()
  let counter = loop_a(1, 0)
  let t1 = monotonic_ns()
  let ms = int.to_float(t1 - t0) /. 1_000_000.0
  io.print(
    "[07] For Break: "
    <> float.to_string(ms)
    <> " ms (c="
    <> int.to_string(counter)
    <> ")\n",
  )
}
