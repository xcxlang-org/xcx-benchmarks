public class bench_04_while_countdown {
    public static void main(String[] args) {
        long counter = 0;
        int a = 1000;
        long t0 = System.nanoTime();
        while (a > 0) {
            int b = 1000;
            while (b > 0) {
                int c = 1000;
                while (c > 0) {
                    counter++;
                    c--;
                }
                b--;
            }
            a--;
        }
        long t1 = System.nanoTime();
        System.out.printf("[04] While Down: %.2f ms%n", (t1 - t0) / 1_000_000.0);
    }
}