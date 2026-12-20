#include <iostream>
#include <chrono>
#include "../loop_barrier.h"
int main() {
    long counter = 0; int a = 1000;
    auto t0 = std::chrono::high_resolution_clock::now();
    while (a > 0) {
        int b = 1000;
        while (b > 0) {
            int c = 1000;
            while (c > 0) {
                counter++;
                BENCH_KEEP_INT(counter);
                c--;
            }
            b--;
        }
        a--;
    }
    auto t1 = std::chrono::high_resolution_clock::now();
    std::chrono::duration<double, std::milli> ms = t1 - t0;
    std::cout << "[04] While Down: " << ms.count() << " ms (c=" << counter << ")\n";
}
