use strict;
use warnings;
use Time::HiRes qw(clock_gettime CLOCK_MONOTONIC);

my $counter = 0;
my $a = 0;
my $t0 = clock_gettime(CLOCK_MONOTONIC);

while ($a < 1000) {
    my $b = 0;
    while ($b < 1000) {
        my $c = 0;
        while ($c < 1000) {
            $counter++;
            $c++;
        }
        $b++;
    }
    $a++;
}

my $t1 = clock_gettime(CLOCK_MONOTONIC);
printf("[03] While Up: %.2f ms\n", ($t1 - $t0) * 1000);