<?php
$counter = 0;
$a = 1000;
$t0 = hrtime(true);

while ($a > 0) {
    $b = 1000;
    while ($b > 0) {
        $c = 1000;
        while ($c > 0) {
            $counter++;
            $c--;
        }
        $b--;
    }
    $a--;
}

$elapsed = (hrtime(true) - $t0) / 1_000_000;
echo "[04] While Down: {$elapsed} ms\n";
?>