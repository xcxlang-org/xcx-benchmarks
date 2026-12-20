use strict;
use warnings;
use Time::HiRes qw(clock_gettime CLOCK_MONOTONIC);

sub add {
    my ($a, $b) = @_;
    return ($a + $b) % 4294967296;
}

sub mul {
    my ($x, $y) = @_;
    return (add($x, $y) * 2) % 4294967296;
}

my $n = 1_000_000;

# --- 1. CROSS_FUNC 1M ---
my $acc = 0;
my $t1 = clock_gettime(CLOCK_MONOTONIC);
for my $i (1 .. $n) {
    $acc = mul($acc, 1) % 4294967296;
}
my $cross_elapsed = (clock_gettime(CLOCK_MONOTONIC) - $t1) * 1000;
my $print_acc = $acc >= 2147483648 ? $acc - 4294967296 : $acc;
printf("cross_func 1M: %.0f ms (acc=%d)\n", $cross_elapsed, $print_acc);

# --- 2. INLINE_ARITH 1M ---
my $acc2 = 0;
my $t2 = clock_gettime(CLOCK_MONOTONIC);
for my $i (1 .. $n) {
    $acc2 = (($acc2 + 1) * 2) % 4294967296;
}
my $inline_elapsed = (clock_gettime(CLOCK_MONOTONIC) - $t2) * 1000;
my $print_acc2 = $acc2 >= 2147483648 ? $acc2 - 4294967296 : $acc2;
printf("inline_arith 1M: %.0f ms (acc2=%d)\n", $inline_elapsed, $print_acc2);

# --- 3. ARRAY ALLOC & TRAVERSE 1M ---
my $t3 = clock_gettime(CLOCK_MONOTONIC);
my @arr;
for my $i (0 .. $n - 1) {
    push @arr, $i, $i * 2;
}
my $total = 0;
for my $i (0 .. $n - 1) {
    $total += $arr[2 * $i] + $arr[2 * $i + 1];
}
my $t4 = clock_gettime(CLOCK_MONOTONIC);
my $alloc_elapsed = ($t4 - $t3) * 1000;
printf("array_alloc_1m: %.0f ms (sum=%d)\n", $alloc_elapsed, $total);