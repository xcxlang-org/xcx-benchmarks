<?php
$counter = 0;
$t0 = hrtime(true);

for ($a = 0; $a <= 998; $a += 2) {
    for ($b = 0; $b <= 998; $b += 2) {
        for ($c = 0; $c <= 998; $c += 2) {
            $counter++;
        }
    }
}

$elapsed = (hrtime(true) - $t0) / 1_000_000;
echo "[02] For Step: {$elapsed} ms\n";
?>