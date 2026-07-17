use strict;
use warnings;
use Time::HiRes qw(clock_gettime CLOCK_MONOTONIC);

my $counter = 0;
my $t0 = clock_gettime(CLOCK_MONOTONIC);

for my $a (1..1000) {
    for my $b (1..1000) {
        for my $c (1..1000) {
            $counter++;
            if ($c % 500 == 0) {
                last;
            }
        }
    }
}

my $t1 = clock_gettime(CLOCK_MONOTONIC);
printf("[07] For Break: %.2f ms\n", ($t1 - $t0) * 1000);