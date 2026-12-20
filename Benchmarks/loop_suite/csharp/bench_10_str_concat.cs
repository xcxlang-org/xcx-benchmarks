using System;
using System.Diagnostics;

class Program {
    static void Main() {
        string s = "";
        var sw = Stopwatch.StartNew();
        for (int i = 0; i < 100000; i++) {
            s += "a";
        }
        sw.Stop();
        Console.WriteLine($"[10] Str Concat 100k: {sw.Elapsed.TotalMilliseconds:F2} ms (len={s.Length})");
    }
}