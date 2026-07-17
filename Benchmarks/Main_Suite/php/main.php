<?php

// --- 1. FIB(30) ---
function fib($n) {
    if ($n <= 1) return $n;
    return fib($n - 1) + fib($n - 2);
}

 $t0 = hrtime(true);
 $res_fib = fib(30);
 $t1 = hrtime(true);
printf("fib(30): %.2f ms (result=%d)\n", ($t1 - $t0) / 1_000_000, $res_fib);

// --- 2. LCG(100M) ---
 $state = 1;
 $iters = 100_000_000;
 $t2 = hrtime(true);
for ($i = 0; $i < $iters; $i++) {
    $state = ($state * 1103515245 + 12345) % 2147483648;
}
 $t3 = hrtime(true);
printf("lcg(100m): %.2f ms (result=%d)\n", ($t3 - $t2) / 1_000_000, $state);

// --- 3. SIEVE(10M) ---
 $limit = 10_000_000;
 $sieve = array_fill(0, $limit + 1, true);
 $t4 = hrtime(true);
for ($i = 2; $i * $i <= $limit; $i++) {
    if ($sieve[$i]) {
        for ($j = $i * $i; $j <= $limit; $j += $i) {
            $sieve[$j] = false;
        }
    }
}
 $prime_count = array_filter($sieve); 
 $prime_count = count($prime_count);
 $t5 = hrtime(true);
printf("sieve: %.2f ms (primes=%d)\n", ($t5 - $t4) / 1_000_000, $prime_count);

// --- 4. JSON (Stdlib) ---
 $payload_arr = [];
for ($i = 0; $i < 1000; $i++) {
    $payload_arr[] = ["id" => $i, "name" => "User_".$i, "active" => true, "tags" => ["a", "b"]];
}
 $json_payload = json_encode($payload_arr);

 $t6 = hrtime(true);
 $data = json_decode($json_payload, true);
 $extracted_name = $data[499]["name"];
 $t7 = hrtime(true);
printf("json: %.2f ms (extracted=%s)\n", ($t7 - $t6) / 1_000_000, $extracted_name);

?>
