public class bench_07_for_break {
    public static void main(String[] args) {
        long counter = 0;
        long t0 = System.nanoTime();
        for (int a = 1; a <= 1000; a++) {
            for (int b = 1; b <= 1000; b++) {
                for (int c = 1; c <= 1000; c++) {
                    counter++;
                    if (c % 500 == 0)
                        break;
                }
            }
        }
        long t1 = System.nanoTime();
        System.out.printf("[07] For Break: %.2f ms%n", (t1 - t0) / 1_000_000.0);
    }
}