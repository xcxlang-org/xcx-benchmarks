<?php
$counter = 0;
$t0 = hrtime(true);

for ($a = 1; $a <= 1000; $a++) {
    for ($b = 1; $b <= 1000; $b++) {
        for ($c = 1; $c <= 1000; $c++) {
            $counter++;
            if ($c % 500 == 0) {
                break;
            }
        }
    }
}

$elapsed = (hrtime(true) - $t0) / 1_000_000;
echo "[07] For Break: {$elapsed} ms\n";
?>