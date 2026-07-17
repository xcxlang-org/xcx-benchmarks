<?php
$counter = 0;
$t0 = hrtime(true);

for ($a = 1; $a <= 1000; $a++) {
    for ($b = 1; $b <= 1000; $b++) {
        for ($c = 1; $c <= 1000; $c++) {
            $counter++;
        }
    }
}

$elapsed = (hrtime(true) - $t0) / 1_000_000;
echo "[01] Triple For: {$elapsed} ms\n";
?>