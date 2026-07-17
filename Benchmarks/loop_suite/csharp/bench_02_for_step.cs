using System;
using System.Diagnostics;

class Program {
    static void Main() {
        long counter = 0;
        var sw = Stopwatch.StartNew();
        for (int a = 0; a <= 998; a += 2) {
            for (int b = 0; b <= 998; b += 2) {
                for (int c = 0; c <= 998; c += 2) {
                    counter++;
                }
            }
        }
        sw.Stop();
        Console.WriteLine($"[02] For Step: {sw.Elapsed.TotalMilliseconds:F2} ms");
    }
}