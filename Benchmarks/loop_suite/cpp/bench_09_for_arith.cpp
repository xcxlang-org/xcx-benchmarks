#include <iostream>
#include <chrono>
#include "../loop_barrier.h"
int main() {
    double acc = 0.0;
    auto t0 = std::chrono::high_resolution_clock::now();
    for (int a = 1; a <= 1000; a++)
        for (int b = 1; b <= 1000; b++) {
            acc += (a * b) / 1000.0;
            BENCH_KEEP_FLOAT(acc);
        }
    auto t1 = std::chrono::high_resolution_clock::now();
    std::chrono::duration<double, std::milli> ms = t1 - t0;
    std::cout << "[09] Float Arith: " << ms.count() << " ms (acc=" << acc << ")\n";
}
