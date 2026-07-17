using System;
using System.Diagnostics;

class Program {
    static void Main() {
        long counter = 0;
        int a = 1000;
        var sw = Stopwatch.StartNew();
        while (a > 0) {
            int b = 1000;
            while (b > 0) {
                int c = 1000;
                while (c > 0) {
                    counter++;
                    c--;
                }
                b--;
            }
            a--;
        }
        sw.Stop();
        Console.WriteLine($"[04] While Down: {sw.Elapsed.TotalMilliseconds:F2} ms");
    }
}