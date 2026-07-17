public class bench_05_for_array {
    public static void main(String[] args) {
        int[] items = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 };
        long counter = 0;
        long t0 = System.nanoTime();
        for (int x = 0; x < 100000; x++) {
            for (int el : items) {
                counter += el;
            }
        }
        long t1 = System.nanoTime();
        System.out.printf("[05] For Array: %.2f ms%n", (t1 - t0) / 1_000_000.0);
    }
}