<?php

function add($a, $b)
{
    return ($a + $b) % 4294967296;
}

function mul($x, $y)
{
    return (add($x, $y) * 2) % 4294967296;
}

// --- 1. CROSS_FUNC 1M ---
$n = 1000000;
$acc = 0;
$t1 = hrtime(true);
for ($i = 0; $i < $n; $i++) {
    $acc = mul($acc, 1) % 4294967296;
}
$cross_elapsed = (hrtime(true) - $t1) / 1_000_000;
$print_acc = $acc >= 2147483648 ? $acc - 4294967296 : $acc;
printf("cross_func 1M: %.0f ms (acc=%d)\n", $cross_elapsed, $print_acc);

// --- 2. INLINE_ARITH 1M ---
$acc2 = 0;
$t2 = hrtime(true);
for ($i = 0; $i < $n; $i++) {
    $acc2 = (($acc2 + 1) * 2) % 4294967296;
}
$inline_elapsed = (hrtime(true) - $t2) / 1_000_000;
$print_acc2 = $acc2 >= 2147483648 ? $acc2 - 4294967296 : $acc2;
printf("inline_arith 1M: %.0f ms (acc2=%d)\n", $inline_elapsed, $print_acc2);

// --- 3. ARRAY ALLOC & TRAVERSE 1M ---
$t3 = hrtime(true);
$arr = [];
for ($i = 0; $i < $n; $i++) {
    $arr[] = $i;
    $arr[] = $i * 2;
}
$total = 0;
for ($i = 0; $i < $n; $i++) {
    $total += $arr[2 * $i] + $arr[2 * $i + 1];
}
$t4 = hrtime(true);
$alloc_elapsed = ($t4 - $t3) / 1_000_000;
printf("array_alloc_1m: %.0f ms (sum=%d)\n", $alloc_elapsed, $total);

?>