use strict;
use warnings;
use Time::HiRes qw(clock_gettime CLOCK_MONOTONIC);

my @items = (1..10);
my $counter = 0;
my $t0 = clock_gettime(CLOCK_MONOTONIC);

for my $x (1..100000) {
    foreach my $el (@items) {
        $counter += $el;
    }
}

my $t1 = clock_gettime(CLOCK_MONOTONIC);
printf("[05] For Array: %.2f ms\n", ($t1 - $t0) * 1000);