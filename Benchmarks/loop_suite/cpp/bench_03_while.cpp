#include <iostream>
#include <chrono>
#include "../loop_barrier.h"
int main() {
    long counter = 0; int a = 0;
    auto t0 = std::chrono::high_resolution_clock::now();
    while (a < 1000) {
        int b = 0;
        while (b < 1000) {
            int c = 0;
            while (c < 1000) {
                counter++;
                BENCH_KEEP_INT(counter);
                c++;
            }
            b++;
        }
        a++;
    }
    auto t1 = std::chrono::high_resolution_clock::now();
    std::chrono::duration<double, std::milli> ms = t1 - t0;
    std::cout << "[03] While Up: " << ms.count() << " ms (c=" << counter << ")\n";
}
