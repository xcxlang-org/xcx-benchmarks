public class bench_08_for_continue {
    public static void main(String[] args) {
        long counter = 0;
        long t0 = System.nanoTime();
        for (int a = 1; a <= 1000; a++) {
            for (int b = 1; b <= 1000; b++) {
                for (int c = 1; c <= 1000; c++) {
                    if (c % 2 == 0)
                        continue;
                    counter++;
                }
            }
        }
        long t1 = System.nanoTime();
        System.out.printf("[08] For Continue: %.2f ms%n", (t1 - t0) / 1_000_000.0);
    }
}