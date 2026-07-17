# XCX Benchmarks

<p align="center">
  <img src="https://raw.githubusercontent.com/xcxlang-org/xcx-branding/main/mascot/lion-benchmarking/lion-benchmarking.webp" width="400" alt="XCX Mascot Lion Benchmarking">
</p>

This project contains the official performance test suite used to measure and compare the performance of the XCX language against other popular runtime environments from the AOT, JIT, and interpreter categories.

The main goal of the repository is to provide a transparent testing environment in which all implementations are subject to identical measurements.

The official language repository can be found here: [xcxlang-org/xcx](https://github.com/xcxlang-org/xcx). The project's homepage is [xcxlang.com](https://xcxlang.com). Test results are available at [xcxlang.com/views/performance.html](https://xcxlang.com/views/performance.html).

## Methodology

The rules and details of test execution, information about measurement rigor, and the results aggregation method are described in the [METHEDOLOGY.md](METHEDOLOGY.md) file.

## Directory Structure

The test directory is organized into independent, topic based suites:

### Main Suite
* fib(30)
* lcg(100m)
* sieve
* json

### Loop Suite
* 10 loop variants (for, for with a step, while, foreach, break, continue, float arithmetic, string concatenation)

### Func & Arith Suite
* CROSS_FUNC 1M
* INLINE_ARITH 1M
* Object Alloc & Traverse