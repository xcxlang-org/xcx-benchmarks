#include <iostream>
#include <chrono>
#include <unordered_set>

int main() {
    std::unordered_set<int> pool = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10};
    volatile long counter = 0;
    auto t0 = std::chrono::high_resolution_clock::now();
    for (int x = 0; x < 100000; x++)
        for (int el : pool) counter += el;
    auto t1 = std::chrono::high_resolution_clock::now();
    std::chrono::duration<double, std::milli> ms = t1 - t0;
    std::cout << "[06] For Set: " << ms.count() << " ms (c=" << counter << ")\n";
}