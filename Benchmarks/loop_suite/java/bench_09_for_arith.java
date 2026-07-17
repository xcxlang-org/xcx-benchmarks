public class bench_09_for_arith {
    public static void main(String[] args) {
        double acc = 0.0;
        long t0 = System.nanoTime();
        for (int a = 1; a <= 1000; a++) {
            for (int b = 1; b <= 1000; b++) {
                acc += (a * b) / 1000.0;
            }
        }
        long t1 = System.nanoTime();
        System.out.printf("[09] Float Arith: %.2f ms%n", (t1 - t0) / 1_000_000.0);
    }
}