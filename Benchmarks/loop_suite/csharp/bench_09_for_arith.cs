using System;
using System.Diagnostics;

class Program {
    static void Main() {
        double acc = 0.0;
        var sw = Stopwatch.StartNew();
        for (int a = 1; a <= 1000; a++) {
            for (int b = 1; b <= 1000; b++) {
                acc += (a * b) / 1000.0;
            }
        }
        sw.Stop();
        Console.WriteLine($"[09] Float Arith: {sw.Elapsed.TotalMilliseconds:F2} ms");
    }
}