use strict;
use warnings;
use Time::HiRes qw(clock_gettime CLOCK_MONOTONIC);

my $counter = 0;
my $t0 = clock_gettime(CLOCK_MONOTONIC);

for (my $a = 0; $a <= 998; $a += 2) {
    for (my $b = 0; $b <= 998; $b += 2) {
        for (my $c = 0; $c <= 998; $c += 2) {
            $counter++;
        }
    }
}

my $t1 = clock_gettime(CLOCK_MONOTONIC);
printf("[02] For Step: %.2f ms (c=%d)\n", ($t1 - $t0) * 1000, $counter);
