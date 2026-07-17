using System;
using System.Diagnostics;

class FuncArith {
    static long Add(long a, long b) => (a + b) % 4294967296L;
    static long Mul(long x, long y) => (Add(x, y) * 2) % 4294967296L;

    static void Main() {
        int n = 1_000_000;
        var sw = Stopwatch.StartNew();

        // --- 1. CROSS_FUNC 1M ---
        long acc = 0;
        sw.Restart();
        for (int i = 0; i < n; i++) {
            acc = (Mul(acc, 1)) % 4294967296L;
        }
        sw.Stop();
        long printAcc = acc >= 2147483648L ? acc - 4294967296L : acc;
        Console.WriteLine($"cross_func 1M: {sw.ElapsedMilliseconds} ms (acc={printAcc})");

        // --- 2. INLINE_ARITH 1M ---
        long acc2 = 0;
        sw.Restart();
        for (int i = 0; i < n; i++) {
            acc2 = ((acc2 + 1) * 2) % 4294967296L;
        }
        sw.Stop();
        long printAcc2 = acc2 >= 2147483648L ? acc2 - 4294967296L : acc2;
        Console.WriteLine($"inline_arith 1M: {sw.ElapsedMilliseconds} ms (acc2={printAcc2})");

        // --- 3. ARRAY ALLOC & TRAVERSE 1M ---
        sw.Restart();
        long[][] arr = new long[n][];
        for (int i = 0; i < n; i++) {
            arr[i] = new long[] { i, i * 2 };
        }
        long total = 0;
        foreach (var item in arr) {
            total += item[0] + item[1];
        }
        sw.Stop();
        Console.WriteLine($"array_alloc_1m: {sw.ElapsedMilliseconds} ms (sum={total})");
    }
}