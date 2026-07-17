use strict;
use warnings;
use Time::HiRes qw(clock_gettime CLOCK_MONOTONIC);

my $counter = 0;
my $a = 1000;
my $t0 = clock_gettime(CLOCK_MONOTONIC);

while ($a > 0) {
    my $b = 1000;
    while ($b > 0) {
        my $c = 1000;
        while ($c > 0) {
            $counter++;
            $c--;
        }
        $b--;
    }
    $a--;
}

my $t1 = clock_gettime(CLOCK_MONOTONIC);
printf("[04] While Down: %.2f ms\n", ($t1 - $t0) * 1000);