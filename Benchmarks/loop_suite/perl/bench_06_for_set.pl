use strict;
use warnings;
use Time::HiRes qw(clock_gettime CLOCK_MONOTONIC);

my %pool = map { $_ => 1 } (1..10);
my $counter = 0;
my $t0 = clock_gettime(CLOCK_MONOTONIC);

for my $x (1..100000) {
    foreach my $el (keys %pool) {
        $counter += $el;
    }
}

my $t1 = clock_gettime(CLOCK_MONOTONIC);
printf("[06] For Set: %.2f ms\n", ($t1 - $t0) * 1000);