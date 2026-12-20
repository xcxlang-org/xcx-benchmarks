public class Main {

    static int fib(int n) {
        if (n <= 1) return n;
        return fib(n - 1) + fib(n - 2);
    }

    public static void main(String[] args) {
        // --- 1. FIB(30) ---
        long t0 = System.nanoTime();
        int resFib = fib(30);
        long t1 = System.nanoTime();
        System.out.printf("fib(30): %.2f ms (result=%d)%n", (t1 - t0) / 1_000_000.0, resFib);

        // --- 2. LCG(100M) ---
        long state = 1L;
        long sink = 0L;
        int iters = 100_000_000;
        long t2 = System.nanoTime();
        for (int i = 0; i < iters; i++) {
            state = (state * 1103515245L + 12345L) % 2147483648L;
            sink = (sink + state) % 2147483648L;
        }
        long t3 = System.nanoTime();
        System.out.printf("lcg(100m): %.2f ms (result=%d, sink=%d)%n", (t3 - t2) / 1_000_000.0, state, sink);

        // --- 3. SIEVE(10M) ---
        int limit = 10_000_000;
        boolean[] sieve = new boolean[limit + 1];
        java.util.Arrays.fill(sieve, true);
        sieve[0] = false;
        sieve[1] = false;

        long t4 = System.nanoTime();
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
        long t5 = System.nanoTime();
        System.out.printf("sieve: %.2f ms (primes=%d)%n", (t5 - t4) / 1_000_000.0, primeCount);

        // --- 4. JSON (NO STDLIB) ---
        System.out.println("json: N/A (Stdlib Penalty Applied)");
    }
}
