using System;
using System.Diagnostics;

class Program {
    static void Main() {
        int[] items = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10};
        long counter = 0;
        var sw = Stopwatch.StartNew();
        for (int x = 0; x < 100000; x++) {
            foreach (int el in items) {
                counter += el;
            }
        }
        sw.Stop();
        Console.WriteLine($"[05] For Array: {sw.Elapsed.TotalMilliseconds:F2} ms");
    }
}