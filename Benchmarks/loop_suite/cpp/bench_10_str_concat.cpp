#include <iostream>
#include <chrono>
#include <string>

int main() {
    std::string s = "";
    auto t0 = std::chrono::high_resolution_clock::now();
    for (int i = 0; i < 100000; i++) {
        s = s + "a";
    }
    auto t1 = std::chrono::high_resolution_clock::now();
    std::chrono::duration<double, std::milli> ms = t1 - t0;
    std::cout << "[10] Str Concat 100k: " << ms.count() << " ms (len=" << s.size() << ")\n";
}