use strict;
use warnings;
use Time::HiRes qw(clock_gettime CLOCK_MONOTONIC);

my $counter = 0;
my $t0 = clock_gettime(CLOCK_MONOTONIC);

for my $a (0..998) {
    next if $a % 2 != 0;
    for my $b (0..998) {
        next if $b % 2 != 0;
        for my $c (0..998) {
            next if $c % 2 != 0;
            $counter++;
        }
    }
}

my $t1 = clock_gettime(CLOCK_MONOTONIC);
printf("[02] For Step: %.2f ms\n", ($t1 - $t0) * 1000);