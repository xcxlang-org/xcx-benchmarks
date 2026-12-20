public class bench_10_str_concat {
    public static void main(String[] args) {
        String s = "";
        long t0 = System.nanoTime();
        for (int i = 0; i < 100000; i++) {
            s += "a";
        }
        long t1 = System.nanoTime();
        System.out.printf("[10] Str Concat 100k: %.2f ms (len=%d)%n", (t1 - t0) / 1_000_000.0, s.length());
    }
}