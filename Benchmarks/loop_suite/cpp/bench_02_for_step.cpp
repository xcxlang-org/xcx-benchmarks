#include <iostream>
#include <chrono>
int main() {
    volatile long counter = 0;
    auto t0 = std::chrono::high_resolution_clock::now();
    for (int a = 0; a <= 998; a += 2)
        for (int b = 0; b <= 998; b += 2)
            for (int c = 0; c <= 998; c += 2) counter++;
    auto t1 = std::chrono::high_resolution_clock::now();
    std::chrono::duration<double, std::milli> ms = t1 - t0;
    std::cout << "[02] For Step: " << ms.count() << " ms (c=" << counter << ")\n";
}