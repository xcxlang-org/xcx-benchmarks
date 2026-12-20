#include <iostream>
#include <chrono>
#include "../loop_barrier.h"

int main() {
    long counter = 0;
    auto t0 = std::chrono::high_resolution_clock::now();
    for (int a = 1; a <= 1000; a++)
        for (int b = 1; b <= 1000; b++)
            for (int c = 1; c <= 1000; c++) {
                counter++;
                BENCH_KEEP_INT(counter);
                if (c % 500 == 0) break;
            }
    auto t1 = std::chrono::high_resolution_clock::now();
    std::chrono::duration<double, std::milli> ms = t1 - t0;
    std::cout << "[07] For Break: " << ms.count() << " ms (c=" << counter << ")\n";
}
