# XCX Benchmark Methodology

This document describes the rules, process, and environment used to generate the performance results for the XCX language in comparison to other popular solutions. The goal of this methodology is to ensure maximum transparency, reliability, and reproducibility of the tests.

## 1. General Assumptions and Fairness Rules

For results to be fair, every implementation of a test, in any language, must meet strict conditions:

**Computational equivalence:** Every language must perform exactly the same mathematical and logical work. Omitting operations is forbidden (for example, dropping a modulo operation in one language while other languages still perform it).

**Preventing Dead Code Elimination (DCE):** No test may rely on "empty" loops. Each benchmark must force the program to produce a final result (for example, a checksum or a specific variable state) and print it to standard output (or return it from the main function). This ensures that AOT and JIT compilers do not strip the measured computation out of the resulting code.

**Idiomatic code:** Code is not translated word for word. Tests use each language's native constructs (for example, the equivalent of foreach, native data structures) while preserving identical algorithmic complexity.

## 2. Execution and Compilation Process

The runtime environment differs depending on the language type, so the following procedures are applied:

**AOT languages (C, C++, Rust, Go, V, etc.):** Code is compiled with an optimization flag set to the maximum performance level (for example, `-O3`, `--release`, `-C opt-level=3`). The measured time is the execution time of the binary itself.

**JIT languages (Java, C#, Node.js, XCX, LuaJIT, etc.):** Due to the nature of Just-In-Time compilation, tests go through a warmup phase. Before the actual measurement, the code is run without timing for a set number of iterations (for example, 10 to 20) to allow the virtual machine to collect profiling statistics and compile hot paths into native code. Only after warmup is the actual, timed run executed.

**Interpreters (Python, Ruby, PHP, Lua, etc.):** Run directly, skipping the warmup phase. The native execution time is measured.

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

### Func & Arith Suite (Functions and Allocation)

A set testing call architecture and memory management:

- **CROSS_FUNC 1M:** One million calls passing arguments between three different functions. Measures function call overhead under conditions where inlining is difficult or impossible.
- **INLINE_ARITH 1M:** The same logic as above, but written inline (without function calls). Allows calculation of the real cost of missing inlining in a given language.
- **Object Alloc & Traverse:** A test of creating and iterating over object structures (replacing the original fib(35)). Measures the performance of the type system and the garbage collector under mass allocation of small objects in a loop.

### HTTP Suite (HTTP Client Performance)

A set testing the direct performance of sending requests (GET and POST), handling network protocols, HTTP client response times, and I/O.

**External library rule:** This benchmark is pragmatic in nature rather than academic. For this reason, languages that do not have a structured HTTP client directly in their standard library (for example, C++, Rust) are not excluded. Instead, the use of the most popular, standard, and widely recognized client libraries within each ecosystem is permitted (for example, `CPR` for C++, `reqwest` for Rust). Server frameworks (such as Express or FastAPI) are not used; only client-side operations are tested. The basis is the simplest, standard way of making HTTP requests available for a given environment.

Test directories for this suite are located in `Benchmarks/http_suite` and follow consistent naming across all target languages from the previous tests.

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

**Table notation:** every value in the json column that results from this penalty (rather than an actual measurement) is marked with an asterisk (*) and accompanied by a footnote referring to this section. This is meant to prevent the penalized value from being misinterpreted as a measured parsing time.

## 5. Results Aggregation

The final ranking in the Main Suite is calculated using the geometric mean (not the arithmetic mean). This is standard practice in performance engineering (used, among others, by TechEmpower), because the geometric mean properly represents proportional rate-of-change metrics and prevents a single extreme result from dominating the final score.