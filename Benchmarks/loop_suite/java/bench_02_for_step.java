public class bench_02_for_step {
    public static void main(String[] args) {
        long counter = 0;
        long t0 = System.nanoTime();
        for (int a = 0; a <= 998; a += 2) {
            for (int b = 0; b <= 998; b += 2) {
                for (int c = 0; c <= 998; c += 2) {
                    counter++;
                }
            }
        }
        long t1 = System.nanoTime();
        System.out.printf("[02] For Step: %.2f ms%n", (t1 - t0) / 1_000_000.0);
    }
}