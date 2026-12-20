import gleam/float
import gleam/int
import gleam/io
import gleam/string

@external(erlang, "loop_suite_ffi", "monotonic_ns")
pub fn monotonic_ns() -> Int

fn concat_loop(i: Int, s: String) -> String {
  case i >= 100_000 {
    True -> s
    False -> concat_loop(i + 1, s <> "a")
  }
}

pub fn main() {
  let t0 = monotonic_ns()
  let s = concat_loop(0, "")
  let t1 = monotonic_ns()
  let ms = int.to_float(t1 - t0) /. 1_000_000.0
  io.print(
    "[10] Str Concat 100k: "
    <> float.to_string(ms)
    <> " ms (len="
    <> int.to_string(string.length(s))
    <> ")\n",
  )
}
