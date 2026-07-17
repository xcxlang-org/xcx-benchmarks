use strict;
use warnings;
use Time::HiRes qw(clock_gettime CLOCK_MONOTONIC);

my $acc = 0.0;
my $t0 = clock_gettime(CLOCK_MONOTONIC);

for my $a (1..1000) {
    for my $b (1..1000) {
        $acc += ($a * $b) / 1000.0;
    }
}

my $t1 = clock_gettime(CLOCK_MONOTONIC);
printf("[09] Float Arith: %.2f ms\n", ($t1 - $t0) * 1000);