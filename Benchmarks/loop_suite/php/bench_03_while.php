<?php
$counter = 0;
$a = 0;
$t0 = hrtime(true);

while ($a < 1000) {
    $b = 0;
    while ($b < 1000) {
        $c = 0;
        while ($c < 1000) {
            $counter++;
            $c++;
        }
        $b++;
    }
    $a++;
}

$elapsed = (hrtime(true) - $t0) / 1_000_000;
echo "[03] While Up: {$elapsed} ms\n";
?>