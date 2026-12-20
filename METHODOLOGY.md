# XCX Benchmark Methodology

This document describes the rules, process, and environment used to generate the performance results for the XCX language in comparison to other popular solutions. The goal of this methodology is to ensure maximum transparency, reliability, and reproducibility of the tests.

## 1. General Assumptions and Fairness Rules

For results to be fair, every implementation of a test, in any language, must meet strict conditions:

**Computational equivalence:** Every language must perform exactly the same mathematical and logical work. Omitting operations is forbidden (for example, dropping a modulo operation in one language while other languages still perform it).

**Preventing Dead Code Elimination (DCE):** No test may rely on "empty" loops. A final result (for example, a checksum or a specific variable state) makes the computation observable when printed to standard output or returned from the main function. This alone does not guarantee that each loop iteration survives optimization; additional retention measures may be necessary.

**Anti-transform rules (verified empirically):** printing a final value is necessary but not sufficient. A further requirement applies to every computational test:

1. **Every intermediate state must contribute to the printed result.** A test whose observable output depends only on the *last* state of a multiplicative recurrence can be legally rewritten by the compiler into a jump-ahead form (`s_(n+d) = a^d * s_n + c_d`) that skips most iterations. This was verified in practice: LLVM-based compilers executed the original 100M-iteration LCG in 1/5 (Rust, unroll d=5) to 1/20 (Zig, unroll d=20) of the multiplications, while GCC executed all of them — a 16x artificial spread on identical source. The LCG test therefore accumulates a checksum (`sink = (sink + state) mod 2^31`) over every iteration and prints it alongside the final state.

**Retention measures:** The main suite's LCG checksum (`sink`) remains part of the common workload in every language. Loop microbenchmarks may additionally use compiler-specific retention barriers when necessary to prevent iteration elimination. Such barriers must preserve the existing arithmetic and iteration counts; they do not justify adding extra arithmetic to other implementations. Barrier costs and restrictions still affect comparability and must be documented.

**Idiomatic code:** Code is not translated word for word. Tests use each language's native constructs (for example, the equivalent of foreach, native data structures) while preserving identical algorithmic complexity.

## 2. Execution and Compilation Process

The runtime environment differs depending on the language type, so the following procedures are applied:

Every runner invocation executes benchmark processes sequentially. Each measured or discarded run starts a fresh process. The runner averages internal timings only when every requested measured run for that benchmark succeeds and reports all expected fields. Discarded runs are validated as well; process startup is outside the internal timers.

**AOT languages (C, C++, Rust, Go, V, etc.):** Code is compiled with an optimization flag set to the maximum performance level (for example, `-O3`, `--release`, `-C opt-level=3`). Compilation happens before the repeated execution phase.

**JIT languages (Java, C#, Node.js, XCX, LuaJIT, etc.):** The runner discards an initial set of process runs, then repeats the measured runs. No process or trained JIT state is retained between runs. JIT compilation triggered inside a timed section is included in its time. This measures repeated fresh-process workloads, rather than a pre-trained JIT in a long-lived process. Repetition reduces dependence on a single sample; the run count alone does not establish a steady-state JIT measurement.

**Interpreters (Python, Ruby, PHP, Lua, etc.):** Run directly, with no discarded initial runs by default.

The counts are defined per suite and category in `benchmark-config.json`, with explicit per-language overrides. The main suite uses 90 measured runs after 20 discarded runs for most JIT runtimes, 30 measured runs for AOT targets, and 20 measured runs for interpreters; Erlang and Gleam use two measured runs. Interpreters use 5 measured runs for each loop test and 20 measured runs for the function/arithmetic suite, with no discarded runs in any of these three suites. `--runs N` and `--discard N` override these counts. `--warmup N` remains a compatibility alias for `--discard N`, not a promise of retained JIT state.

**Runner controls:** `run_bench.ps1` and `run_bench.sh` are independent native implementations using the same `benchmark-config.json` policy. Neither requires a Python engine; both run benchmarks sequentially. An OS-backed lock prevents simultaneous runner invocations. Build errors stop measurement of that language; timeouts, process errors, or incomplete timing output invalidate the affected benchmark and produce a nonzero overall exit code. The runner does not replace failed samples with retries or silently average a smaller batch.

**Reproducibility:** Each real invocation writes a JSON report with measured and discarded samples, raw process output, commands, source hashes, tool version probes, system metadata, the configuration hash, and summary statistics. Tables retain the arithmetic mean; median and sample standard deviation are diagnostic data. A 10% coefficient-of-variation warning is a heuristic, not evidence of statistical significance or stability. No retained JIT process or adaptive run-count policy has been introduced. See README.md for entry points and report fields.

## 3. Test Suite Structure

Benchmarks are divided into categories to precisely highlight the strengths and weaknesses of each compiler.

### Main Suite (Primary Table)

A set of 4 tests intended to provide a general comparison of "raw" performance and ecosystem. Results in this table are aggregated using the geometric mean.

- **fib(30):** A deep recursion test. Measures call stack overhead without optimizations such as tail call optimization.
- **lcg(100m):** A linear integer arithmetic test (100 million iterations of an LCG generator). Measures the JIT/AOT engine's ability to map simple operations to CPU registers without memory allocation.
- **sieve:** A Sieve of Eratosthenes test (for example, up to 10 million). Measures random memory access performance, mutation of large arrays, and CPU cache locality efficiency.
- **json:** A test of parsing a complex, nested JSON document without using external files (an in-memory string). Measures heap allocation overhead and pressure on the garbage collector.

### Loop Suite (Loops, Detailed)

A set of 10 loop variants (plain for, for with a step, while counting up/down, for over an array, for over a set, break, continue, float arithmetic, string concatenation). Used for a granular examination of how the compiler handles specific control flow branches and loop optimizations.

C and C++ numeric loop tests (01-09) use the shared `loop_barrier.h` after each accumulator update. Its empty GCC/Clang extended-asm statements have a read/write register operand: a general register for integer counters and a floating-point register for the float test (x86 with SSE2 or AArch64). The updated value becomes opaque to the optimizer without forcing a volatile memory access or a CPU fence. This prevents collapsing the accumulator updates into a precomputed total, while still allowing other optimizations such as unrolling. Generated code must be checked for the compiler and target used. Other languages retain their existing retention mechanisms; their overhead is not assumed to be identical. String concatenation (10) is unchanged.

### Func & Arith Suite (Functions and Allocation)

A set testing call architecture and memory management:

- **CROSS_FUNC 1M:** One million iterations written using an `add` and a `mul` helper. Normal compiler and runtime inlining is allowed; the result includes their ability to optimize these calls.
- **INLINE_ARITH 1M:** The same logic written inline. Its comparison with CROSS_FUNC measures the resulting difference after normal optimization, rather than guaranteeing a particular number of machine-level calls.
- **Array Alloc & Traverse:** A test of appending two million integers to an initially empty or small growable collection, then reading and summing the pairs. The measured section includes collection growth and traversal.

## 4. The "No Native JSON" Penalty Rule (Stdlib Penalty)

One of the pillars of the XCX language is a native, optimized standard library. For the JSON test, a strict rule applies: only mechanisms built into the language (the standard library) may be used. External dependencies (for example, simdjson for C++ or serde for Rust) are forbidden.

However, to fairly include these results in the final ranking (geometric mean) without artificially zeroing out the score of languages that, by definition, have no built-in parser (which would make the geometric mean impossible to calculate), a "Stdlib Penalty" mechanism is applied:

Languages without built-in JSON support do not receive an "N/A" value (which would break the geometric mean). Instead, they receive a score calculated as follows:

1. For each language that has native JSON support in its standard library, the ratio of its json time to the geometric mean of its other three test results (fib, lcg, sieve) is calculated:

   `r = json_time / GM3(fib, lcg, sieve)`

2. From these ratios, the median (median_ratio) is determined. It represents the typical, expected cost of JSON parsing relative to the general performance of a given environment.

3. For a language without built-in JSON, the penalty is:

   `penalty = GM3(fib, lcg, sieve) [for that language] x median_ratio x 1.5`

The 1.5 multiplier (+50%) reflects the additional cost of reaching for a solution outside the standard library: research, dependency installation, and the risk of version incompatibility.

**Rationale:** this result does not reflect the actual parsing speed in the given language (since it was not measured, and the prohibition above is absolute), but rather the real "ecosystem overhead," scaled proportionally to how fast or slow the given environment is overall. A language that is generally very fast pays a proportionally low penalty; a generally slow language pays a higher penalty, consistent with the fact that in practice, installing and using an external library in a slow ecosystem costs more time and effort than in a fast, mature one.

**Baseline availability:** At least one valid stdlib-JSON measurement from the same invocation is required to calculate the median ratio. If the selected languages provide no baseline, penalties and the full geometric-mean ranking remain unavailable. No synthetic default ratio is substituted.

**Table notation:** every value in the json column that results from this penalty (rather than an actual measurement) is marked with an asterisk (*) and accompanied by a footnote referring to this section. This is meant to prevent the penalized value from being misinterpreted as a measured parsing time.

## 5. Results Aggregation

The final ranking in the Main Suite is calculated using the geometric mean (not the arithmetic mean). This is standard practice in performance engineering (used, among others, by TechEmpower), because the geometric mean properly represents proportional rate-of-change metrics and prevents a single extreme result from dominating the final score.

## 6. Benchmark Suite Versioning

The benchmark suite is versioned independently of the XCX compiler version, so that a change to a test definition is never mistaken for a change in language performance. Every results table printed by the runner and every table published in `RESULTS.md` is stamped with the suite version it was measured under.

**Version semantics** (`0.x.y`):

- **x** — a definition change of any test that makes results non-comparable with earlier tables (anti-DCE countermeasures, iteration counts, payload changes, penalty rules).
- **y** — tests or languages added/removed without redefining existing tests.
- **z** — corrections to code or documentation that do not affect what is measured.

**Version history:**

- **0.1.0** — the first tracked definition, as measured on 2026-09-04: LCG sink checksum required for all languages, func/arith affine accumulator (`acc = ((acc + 1) * 2) mod 2^32`), stdlib-JSON set of 10 languages.
- **0.2.0** (2026-09-27) — (a) stdlib-JSON set extended from 10 to 16 languages (`go`, `nim`, `crystal`, `perl`, `v`, `erlang` now parse JSON with their standard libraries instead of taking the penalty; penalty values recomputed with the new median); (b) this document corrected — the never-implemented quadratic-accumulator claim was removed and the affine accumulator is documented as the actual test; (c) XCX gained a second LCG variant `main_sink.xcx` with the checksum alongside `main.xcx` (without it). A 20-run A/B on 2026-09-27 put the checksum cost at ~11% (104.65 → 116.20 ms median). Results tables state which LCG variant XCX was measured with.
- **0.3.0** (2026-09-27) — Common Lisp (SBCL 2.6.9, Windows x86-64) added as the 27th language, JIT category (SBCL compiles to native code at load). Main suite measured on 2026-09-27; the loop, func_arith and http suites follow later. Common Lisp has no stdlib JSON parser, so the stdlib penalty applies.
- **0.4.0** (2026-09-27) — XCX's `main.xcx` now includes the LCG sink checksum; section 1 (anti-transform rules) applies to all 27 languages without exception. The previous no-checksum variant is preserved as `main_nosink.xcx` (not measured by the runner). XCX LCG results from earlier tables (measured without the checksum) are not comparable with v0.4.0 measurements.

- **0.5.0** (2026-12-15) - Zig now measures JSON through `std.json` and joins the 17 stdlib-JSON runtimes, changing the penalty baseline. R's allocation test grows an initially empty vector; Julia's function tests allow normal inlining without a special retention barrier; Rust's string test no longer forces a clone; Perl's stepped loop advances by two directly. XCX loop syntax is updated for 5.0a. Initial discarded process runs are documented explicitly; process lifetime and run counts are unchanged. Re-measure affected results under this definition.

- **0.6.0** (2026-12-15) - C and C++ loop tests 01-09 replace volatile accumulator variables with register retention barriers. Workloads, iteration counts, printed results, and all main-suite LCG checksums are unchanged. Re-measure C/C++ loop results because the former forced memory accesses are no longer required.

**Comparability rule:** results are only comparable within the same suite version. A changelog or article comparing performance across XCX releases must either use numbers from a single suite version or state the re-baseline explicitly (optionally re-measuring the older release under the new definition).
