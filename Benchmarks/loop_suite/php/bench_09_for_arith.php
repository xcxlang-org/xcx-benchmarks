<?php
$acc = 0.0;
$t0 = hrtime(true);

for ($a = 1; $a <= 1000; $a++) {
    for ($b = 1; $b <= 1000; $b++) {
        $acc += ($a * $b) / 1000.0;
    }
}

$elapsed = (hrtime(true) - $t0) / 1_000_000;
echo "[09] Float Arith: {$elapsed} ms\n";
?>