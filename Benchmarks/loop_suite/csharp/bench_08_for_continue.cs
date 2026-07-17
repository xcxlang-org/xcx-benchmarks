using System;
using System.Diagnostics;

class Program {
    static void Main() {
        long counter = 0;
        var sw = Stopwatch.StartNew();
        for (int a = 1; a <= 1000; a++) {
            for (int b = 1; b <= 1000; b++) {
                for (int c = 1; c <= 1000; c++) {
                    if (c % 2 == 0) continue;
                    counter++;
                }
            }
        }
        sw.Stop();
        Console.WriteLine($"[08] For Continue: {sw.Elapsed.TotalMilliseconds:F2} ms");
    }
}