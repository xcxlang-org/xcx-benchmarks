<?php
$str = "";
$t0 = hrtime(true);

for ($i = 0; $i < 100000; $i++) {
    $str .= "a";
}

$elapsed = (hrtime(true) - $t0) / 1_000_000;
echo "[10] Str Concat 100k: {$elapsed} ms (len=" . strlen($str) . ")\n";
?>