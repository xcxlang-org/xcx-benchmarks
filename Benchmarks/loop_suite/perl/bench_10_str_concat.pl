use strict;
use warnings;
use Time::HiRes qw(clock_gettime CLOCK_MONOTONIC);

my $s = "";
my $t0 = clock_gettime(CLOCK_MONOTONIC);

for my $i (1..100000) {
    $s .= "a";
}

my $t1 = clock_gettime(CLOCK_MONOTONIC);
printf("[10] Str Concat 100k: %.2f ms (len=%d)\n", ($t1 - $t0) * 1000, length($s));