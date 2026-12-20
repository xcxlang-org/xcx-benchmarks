# XCX Benchmarks

<p align="center">
  <img src="https://raw.githubusercontent.com/xcxlang-org/xcx-branding/main/mascot/lion-benchmarking/lion-benchmarking.webp" width="400" alt="XCX Mascot Lion Benchmarking">
</p>

This project contains the official performance test suite used to measure and compare the performance of the XCX language against other popular runtime environments from the AOT, JIT, and interpreter categories.

The main goal of the repository is to provide a transparent testing environment in which all implementations are subject to identical measurements.

The official language repository can be found here: [xcxlang-org/xcx](https://github.com/xcxlang-org/xcx). The project's homepage is [xcxlang.com](https://xcxlang.com). Test results are available at [xcxlang.com/views/performance.html](https://xcxlang.com/views/performance.html).

## Methodology

The rules and details of test execution, information about measurement rigor, and the results aggregation method are described in the [METHODOLOGY.md](METHODOLOGY.md) file.

The benchmark suite itself is versioned (currently **0.6.0**) - every results table is stamped with the version it was measured under, and results are only comparable within one version. See METHODOLOGY.md, section 6.

## Directory Structure

The test directory (`Benchmarks/`) is organized into independent, topic-based suites:

### main_suite
* fib(30)
* lcg(100m)
* sieve
* json

### loop_suite
* 10 loop variants (for, for with a step, while, foreach, break, continue, float arithmetic, string concatenation)

### func_arith
* CROSS_FUNC 1M (function call overhead)
* INLINE_ARITH 1M (the same logic inlined)
* Array Alloc & Traverse (two million appended integers)

Every suite contains one directory per language with identical naming across suites.

## Native Runners

The supported entry points are **run_bench.ps1** for Windows PowerShell
5.1+/PowerShell 7 and **run_bench.sh** for POSIX systems. Each runner
handles compilation, processes, parsing, and reporting itself.

Both read `benchmark-config.json`: benchmark version, language registry,
compile flags, suite definitions, measured/discarded process counts, and
stdlib JSON support. This is the common source of measurement policy.

- `runner-windows.ps1` contains native PowerShell helpers.
- `runner-process.cs` provides Windows Job Object ownership, loaded through PowerShell's built-in `Add-Type`.
- `runner-format.jq` contains JSON parsing, statistics, and table formatting for SH.

The PowerShell runner needs no Python installation or PowerShell modules.
The SH runner needs **jq 1.6+, GNU timeout (or gtimeout), flock, awk, and
usual POSIX utilities**, plus `sha256sum` or `shasum`. Linux normally
provides the GNU utilities; other POSIX systems need compatible tools.
Each selected benchmark also needs its own compiler/runtime. Python is
required only when Python is selected as a benchmark target.

## Running

From the repository directory, in PowerShell:

```powershell
.\run_bench.ps1 check
.\run_bench.ps1 list
.\run_bench.ps1 main --languages xcx node c cpp
.\run_bench.ps1 loop --languages c cpp --runs 15 --discard 0
.\run_bench.ps1 all --dry-run
```

From a POSIX shell:

```sh
sh ./run_bench.sh check
sh ./run_bench.sh list
sh ./run_bench.sh main --languages xcx node c cpp
sh ./run_bench.sh loop --languages c cpp --runs 15 --discard 0
sh ./run_bench.sh all --dry-run
```

Absolute script paths work from another working directory. Quote paths
containing spaces. Markdown tables go to stdout; progress/errors go to
stderr. `all` runs the suites present in the checkout.

| Option | Meaning |
|---|---|
| `--languages LANG...` | Select registered languages; `r` is accepted for `R`. |
| `--only-jit` / `--only-aot` / `--only-interpreted` | Include selected categories; multiple flags form a union. |
| `--runs N` | Override measured fresh-process runs; must be positive. |
| `--discard N` | Override discarded fresh-process runs; must be non-negative. `--warmup` remains a compatibility alias. |
| `--timeout SECONDS` | Override the per-process suite timeout. |
| `--compile-timeout SECONDS` | Limit each build command; default 300 seconds. |
| `--skip-compile` | Use existing artifacts; their correspondence to current sources is the caller's responsibility. |
| `--output FILE` | Choose the JSON report path; existing reports are refused. |
| `--verbose LANG...` | Log each sample's stdout/stderr for these languages. |
| `--newest` | Use `XCX_NEWEST_EXE` or the sibling `xcx5.0a_workspace/target/release/xcx` build (with `.exe` on Windows). |
| `--xcx-no-jit` | Add the optional XCX `--no-jit` variant when XCX is selected. |
| `--dry-run` | Preview sources, build commands, and process counts without builds, measurements, reports, or locks. |
| `--version` / `--help` | Show the benchmark version or CLI help. |

Executable overrides accept one executable path, not a shell command:
`CC`, `CXX`, `PYTHON_EXE` (CPython target), `PYPY_EXE`, and
`XCX_NEWEST_EXE`. Otherwise discovery starts with PATH. On Windows,
CPython discovery also checks installer directories derived from the
current user/system folders, PEP 514 registry entries in both registry
views, and installed-runtime listings from `py`/`pymanager`. Working Store
aliases are also probed if no direct executable has been found. Launcher
queries only list existing installations; they do not request downloads.
Unregistered installations at arbitrary locations can use `PYTHON_EXE`.
CPython and PyPy are checked as separate implementations. On Windows, C/C++ samples put their
compiler's directory first in the child PATH to select matching MinGW DLLs.

## Measurement and Reports

All benchmark processes run **sequentially**, each sample in a **fresh
process**. Discarded executions carry no trained JIT into later samples.
Internal benchmark timers exclude process startup and include JIT work
that occurs inside the timed section. Workloads and checksums are defined
by the benchmark implementations. Interpreter defaults are 20 measured
runs for `main`, 5 for each of the 10 `loop` tests, and 20 for
`func_arith`, with no discarded runs. AOT/JIT defaults and language-specific
overrides remain defined in `benchmark-config.json`.

Every measured and discarded sample must exit successfully and contain
all expected timing fields. A failed build never falls back to an old
binary. A failed or malformed sample invalidates that benchmark; its
partial batch cannot produce a ranking average. Failures make the
overall command return nonzero. Samples are not silently retried or
removed as outliers.

The table retains arithmetic means. JSON adds count, median, minimum,
maximum, sample standard deviation, and coefficient of variation. A
deviation above 10% of the mean produces a diagnostic warning; this is a
heuristic, not a statistical stability test. One sample has no estimated
standard deviation. Zero-only timings are reported with a resolution
warning and cannot form an aggregate ranking.

Every real run saves `results/<UTC timestamp>_<pid>.json` under the
repository, unless `--output` selects another location. Relative output
paths use the caller's working directory. Reports contain:

- version, timestamps, status, arguments, system details, and configuration hash;
- source hashes, actual commands, build results, and tool version probes;
- measured and discarded samples with stdout/stderr, exit status, and parsed metrics;
- summary statistics and measured results separately from calculated JSON penalties.

The SH wall-time diagnostic has one-second resolution; rankings use the
benchmark's internal millisecond timings on both platforms. Reports are
replaced atomically and checkpointed between languages. Handled
interruptions preserve a partial report. Timeouts/cancellation stop owned
children using Windows Job Objects or GNU timeout process groups.

The native runners use an OS lock at `.bench_lock`. A stale file is
harmless; the OS releases its lock when the owning process dies.
`--force` is accepted for compatibility and cannot bypass an active lock.

Exit codes: `0` success; `1` failed/incomplete benchmark or tool check;
`2` invalid arguments, lock, or setup; `130` handled interruption.

A stdlib JSON penalty needs at least one valid measured stdlib-JSON
baseline in the same invocation. With no baseline, the penalty and full
ranking remain unavailable. No default ratio is invented.

## Validation

```powershell
.\tests\test_runners.ps1
```

These checks exercise both parsers/statistics against shared fixtures,
plus real PowerShell CLI runs for discarded samples, incomplete batches,
timeouts, stale binaries after build failures, lock contention, paths
with spaces, and report preservation. Python discovery fixtures also
cover PATH shadowing, off-PATH installations, launcher-only discovery,
Store aliases, explicit overrides, Python 2 rejection, and unavailable
interpreters without requiring a particular local Python installation.
jq checks run when jq is installed.
SH process orchestration additionally needs testing on a POSIX host;
restricted Windows sandboxes may prevent MSYS from starting.

Design references: [pyperf result analysis](https://pyperf.readthedocs.io/en/latest/analyze.html)
and [hyperfine](https://github.com/sharkdp/hyperfine).

## Supported Languages and Runtimes

The registry contains 26 languages/runtime environments, plus the optional XCX no-JIT variant. Missing source directories are skipped per suite.

| Category | Language / Runtime | Candidate Command(s) |
|---|---|---|
| **Interpreted** (6) | Python, PHP, Ruby, Lua, Perl, R | `python`, `php`, `ruby`, `lua`, `perl`, `Rscript` |
| **JIT Compiled** (11) | XCX, C# (.NET), Java, LuaJIT, Node.js, Bun, Deno, PyPy, Erlang, Julia, Gleam | `xcx`, `dotnet`, `java`/`javac`, `luajit`, `node`, `bun`, `deno`, `pypy`, `erl`/`erlc`, `julia`, `gleam` |
| **AOT Compiled** (9) | C, C++, Rust, Go, Zig, V, Nim, Crystal, Dart | `gcc`/`clang`, `g++`/`clang++`, `rustc`/`cargo`, `go`, `zig`, `v`, `nim`, `crystal`, `dart` |
