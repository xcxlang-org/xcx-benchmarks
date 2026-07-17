using System;
using System.Diagnostics;

class Program {
    static void Main() {
        long counter = 0;
        int a = 0;
        var sw = Stopwatch.StartNew();
        while (a < 1000) {
            int b = 0;
            while (b < 1000) {
                int c = 0;
                while (c < 1000) {
                    counter++;
                    c++;
                }
                b++;
            }
            a++;
        }
        sw.Stop();
        Console.WriteLine($"[03] While Up: {sw.Elapsed.TotalMilliseconds:F2} ms");
    }
}