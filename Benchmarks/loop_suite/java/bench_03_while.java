public class bench_03_while {
    public static void main(String[] args) {
        long counter = 0;
        int a = 0;
        long t0 = System.nanoTime();
        while (a < 1000) {
            int b = 0;
            while (b < 1000) {
                int c = 0;
                while (c < 1000) {
                    counter++;
                    c++;
                }
                b++;
            }
            a++;
        }
        long t1 = System.nanoTime();
        System.out.printf("[03] While Up: %.2f ms%n", (t1 - t0) / 1_000_000.0);
    }
}