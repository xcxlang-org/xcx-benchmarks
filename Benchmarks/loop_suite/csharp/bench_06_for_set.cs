using System;
using System.Collections.Generic;
using System.Diagnostics;

class Program {
    static void Main() {
        var pool = new HashSet<int> { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 };
        long counter = 0;
        var sw = Stopwatch.StartNew();
        for (int x = 0; x < 100000; x++) {
            foreach (int el in pool) {
                counter += el;
            }
        }
        sw.Stop();
        Console.WriteLine($"[06] For Set: {sw.Elapsed.TotalMilliseconds:F2} ms");
    }
}