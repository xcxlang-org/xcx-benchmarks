import java.util.Arrays;

public class FuncArith {
    static long add(long a, long b) {
        return (a + b) % 4294967296L;
    }

    static long mul(long x, long y) {
        return (add(x, y) * 2L) % 4294967296L;
    }

    public static void main(String[] args) {
        int n = 1_000_000;

        // --- 1. CROSS_FUNC 1M ---
        long acc = 0;
        long t1 = System.nanoTime();
        for (int i = 0; i < n; i++) {
            acc = mul(acc, 1L) % 4294967296L;
        }
        long crossElapsed = (System.nanoTime() - t1) / 1_000_000;
        long printAcc = acc >= 2147483648L ? acc - 4294967296L : acc;
        System.out.printf("cross_func 1M: %d ms (acc=%d)%n", crossElapsed, printAcc);

        // --- 2. INLINE_ARITH 1M ---
        long acc2 = 0;
        long t2 = System.nanoTime();
        for (int i = 0; i < n; i++) {
            acc2 = ((acc2 + 1L) * 2L) % 4294967296L;
        }
        long inlineElapsed = (System.nanoTime() - t2) / 1_000_000;
        long printAcc2 = acc2 >= 2147483648L ? acc2 - 4294967296L : acc2;
        System.out.printf("inline_arith 1M: %d ms (acc2=%d)%n", inlineElapsed, printAcc2);

        // --- 3. ARRAY ALLOC & TRAVERSE 1M ---
        long t3 = System.nanoTime();
        long[] arr = new long[16];
        int len = 0;
        for (int i = 0; i < n; i++) {
            if (len == arr.length) arr = Arrays.copyOf(arr, arr.length * 2);
            arr[len++] = i;
            arr[len++] = 2L * i;
        }
        long total = 0;
        for (int i = 0; i < n; i++) {
            total += arr[2 * i] + arr[2 * i + 1];
        }
        long allocElapsed = (System.nanoTime() - t3) / 1_000_000;
        System.out.printf("array_alloc_1m: %d ms (sum=%d)%n", allocElapsed, total);
    }
}