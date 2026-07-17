<?php
$pool = array_combine(range(1, 10), range(1, 10));
$counter = 0;
$t0 = hrtime(true);

for ($x = 0; $x < 100000; $x++) {
    foreach ($pool as $el) {
        $counter += $el;
    }
}

$elapsed = (hrtime(true) - $t0) / 1_000_000;
echo "[06] For Set: {$elapsed} ms\n";
?>