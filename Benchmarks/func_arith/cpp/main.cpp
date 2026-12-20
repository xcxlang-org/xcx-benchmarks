#include <iomanip>
#include <iostream>
#include <vector>
#include <chrono>

long long add(long long a, long long b) {
    return (a + b) % 4294967296L;
}

long long mul(long long x, long long y) {
    return (add(x, y) * 2) % 4294967296LL;
}

int main() {
    int n = 1000000;
    std::cout << std::fixed << std::setprecision(2);

    // --- 1. CROSS_FUNC 1M ---
    long long acc = 0;
    auto t0 = std::chrono::high_resolution_clock::now();
    for (int i = 0; i < n; i++) {
        acc = mul(acc, 1) % 4294967296LL;
    }
    auto t1 = std::chrono::high_resolution_clock::now();
    std::chrono::duration<double, std::milli> cross_ms = t1 - t0;
    long long print_acc = acc >= 2147483648L ? acc - 4294967296L : acc;
    std::cout << "cross_func 1M: " << cross_ms.count() << " ms (acc=" << print_acc << ")\n";

    // --- 2. INLINE_ARITH 1M ---
    long long acc2 = 0;
    t0 = std::chrono::high_resolution_clock::now();
    for (int i = 0; i < n; i++) {
        acc2 = ((acc2 + 1) * 2) % 4294967296LL;
    }
    t1 = std::chrono::high_resolution_clock::now();
    std::chrono::duration<double, std::milli> inline_ms = t1 - t0;
    long long print_acc2 = acc2 >= 2147483648L ? acc2 - 4294967296L : acc2;
    std::cout << "inline_arith 1M: " << inline_ms.count() << " ms (acc2=" << print_acc2 << ")\n";

    // --- 3. ARRAY ALLOC & TRAVERSE 1M ---
    t0 = std::chrono::high_resolution_clock::now();
    std::vector<long long> arr;
    for (int i = 0; i < n; i++) {
        arr.push_back(i);
        arr.push_back(2LL * i);
    }
    long long total = 0;
    for (int i = 0; i < n; i++) {
        total += arr[2 * i] + arr[2 * i + 1];
    }
    t1 = std::chrono::high_resolution_clock::now();
    std::chrono::duration<double, std::milli> alloc_ms = t1 - t0;
    std::cout << "array_alloc_1m: " << alloc_ms.count() << " ms (sum=" << total << ")\n";

    return 0;
}