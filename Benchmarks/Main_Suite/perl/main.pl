use strict;
use warnings;
use Time::HiRes qw(clock_gettime CLOCK_MONOTONIC);
use JSON::PP;

# --- 1. FIB(30) ---
sub fib {
    my $n = shift;
    return $n if $n <= 1;
    return fib($n - 1) + fib($n - 2);
}

my $t0 = clock_gettime(CLOCK_MONOTONIC);
my $res_fib = fib(30);
my $t1 = clock_gettime(CLOCK_MONOTONIC);
printf("fib(30): %.2f ms (result=%d)\n", ($t1 - $t0) * 1000, $res_fib);

# --- 2. LCG(100M) ---
my $state = 1;
my $sink = 0;
my $iters = 100_000_000;
my $t2 = clock_gettime(CLOCK_MONOTONIC);
for (1 .. $iters) {
    $state = ($state * 1103515245 + 12345) % 2147483648;
    $sink = ($sink + $state) % 2147483648;
}
my $t3 = clock_gettime(CLOCK_MONOTONIC);
printf("lcg(100m): %.2f ms (result=%d, sink=%d)\n", ($t3 - $t2) * 1000, $state, $sink);

# --- 3. SIEVE(10M) ---
my $limit = 10_000_000;
my @sieve = (1) x ($limit + 1);
 $sieve[0] = 0;
 $sieve[1] = 0;

my $t4 = clock_gettime(CLOCK_MONOTONIC);
for (my $i = 2; $i * $i <= $limit; $i++) {
    if ($sieve[$i]) {
        for (my $j = $i * $i; $j <= $limit; $j += $i) {
            $sieve[$j] = 0;
        }
    }
}
my $prime_count = 0;
 $prime_count += $_ for @sieve;
my $t5 = clock_gettime(CLOCK_MONOTONIC);
printf("sieve: %.2f ms (primes=%d)\n", ($t5 - $t4) * 1000, $prime_count);

# --- 4. JSON (STDLIB) ---
my @users;
for my $i (0 .. 999) {
    push @users, { id => $i, name => "User_$i",
                   active => JSON::PP::true, tags => ["a", "b"] };
}
my $json_payload = encode_json(\@users);

my $t6 = clock_gettime(CLOCK_MONOTONIC);
my $json_data = decode_json($json_payload);
my $extracted = $json_data->[499]{name};
my $t7 = clock_gettime(CLOCK_MONOTONIC);
printf("json: %.2f ms (extracted=%s)\n", ($t7 - $t6) * 1000, $extracted);
