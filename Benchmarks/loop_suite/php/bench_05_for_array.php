<?php
$items = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10];
$counter = 0;
$t0 = hrtime(true);

for ($x = 0; $x < 100000; $x++) {
    foreach ($items as $el) {
        $counter += $el;
    }
}

$elapsed = (hrtime(true) - $t0) / 1_000_000;
echo "[05] For Array: {$elapsed} ms\n";
?>