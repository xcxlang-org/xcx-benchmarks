using System;
using System.Diagnostics;
using System.Text.Json;
using System.Collections.Generic;
using System.Text;

class MainSuite {

    static int Fib(int n) {
        if (n <= 1) return n;
        return Fib(n - 1) + Fib(n - 2);
    }

    static void Main() {
        // --- 1. FIB(30) ---
        var sw = Stopwatch.StartNew();
        int resFib = Fib(30);
        sw.Stop();
        Console.WriteLine($"fib(30): {sw.Elapsed.TotalMilliseconds:F2} ms (result={resFib})");

        // --- 2. LCG(100M) ---
        long state = 1L;
        long sink = 0L;
        int iters = 100_000_000;
        sw.Restart();
        for (int i = 0; i < iters; i++) {
            state = (state * 1103515245L + 12345L) % 2147483648L;
            sink = (sink + state) % 2147483648L;
        }
        sw.Stop();
        Console.WriteLine($"lcg(100m): {sw.Elapsed.TotalMilliseconds:F2} ms (result={state}, sink={sink})");

        // --- 3. SIEVE(10M) ---
        int limit = 10_000_000;
        bool[] sieve = new bool[limit + 1];
        Array.Fill(sieve, true);
        sieve[0] = false;
        sieve[1] = false;

        sw.Restart();
        for (int i = 2; i * i <= limit; i++) {
            if (sieve[i]) {
                for (int j = i * i; j <= limit; j += i) {
                    sieve[j] = false;
                }
            }
        }
        int primeCount = 0;
        for (int i = 2; i <= limit; i++) {
            if (sieve[i]) primeCount++;
        }
        sw.Stop();
        Console.WriteLine($"sieve: {sw.Elapsed.TotalMilliseconds:F2} ms (primes={primeCount})");

        // --- 4. JSON (STDLIB) ---
        var payloadList = new List<Dictionary<string, object>>();
        for (int i = 0; i < 1000; i++) {
            payloadList.Add(new Dictionary<string, object> {
                {"id", i}, {"name", $"User_{i}"}, {"active", true}, {"tags", new[] {"a", "b"}}
            });
        }
        string jsonPayload = JsonSerializer.Serialize(payloadList);

        sw.Restart();
        var data = JsonSerializer.Deserialize<JsonElement>(jsonPayload);
        string extractedName = data[499].GetProperty("name").GetString();
        sw.Stop();
        Console.WriteLine($"json: {sw.Elapsed.TotalMilliseconds:F2} ms (extracted={extractedName})");
    }
}
