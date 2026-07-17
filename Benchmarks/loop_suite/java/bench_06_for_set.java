import java.util.HashSet;
import java.util.Set;

public class bench_06_for_set {
    public static void main(String[] args) {
        Set<Integer> pool = new HashSet<>();
        for (int i = 1; i <= 10; i++)
            pool.add(i);

        long counter = 0;
        long t0 = System.nanoTime();
        for (int x = 0; x < 100000; x++) {
            for (int el : pool) {
                counter += el;
            }
        }
        long t1 = System.nanoTime();
        System.out.printf("[06] For Set: %.2f ms%n", (t1 - t0) / 1_000_000.0);
    }
}