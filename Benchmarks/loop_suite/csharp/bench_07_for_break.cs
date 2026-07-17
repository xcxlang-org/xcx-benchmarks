using System;
using System.Diagnostics;

class Program {
    static void Main() {
        long counter = 0;
        var sw = Stopwatch.StartNew();
        for (int a = 1; a <= 1000; a++) {
            for (int b = 1; b <= 1000; b++) {
                for (int c = 1; c <= 1000; c++) {
                    counter++;
                    if (c % 500 == 0) break;
                }
            }
        }
        sw.Stop();
        Console.WriteLine($"[07] For Break: {sw.Elapsed.TotalMilliseconds:F2} ms");
    }
}