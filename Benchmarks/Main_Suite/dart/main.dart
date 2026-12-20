import 'dart:convert';
import 'dart:typed_data';

int fib(int n) {
  if (n <= 1) return n;
  return fib(n - 1) + fib(n - 2);
}

void main() {
  // --- 1. FIB(30) ---
  final sw0 = Stopwatch()..start();
  final resFib = fib(30);
  sw0.stop();
  final fibMs = sw0.elapsedMicroseconds / 1000.0;
  print('fib(30): ${fibMs.toStringAsFixed(2)} ms (result=$resFib)');

  // --- 2. LCG(100M) ---
  var state = 1;
  var sink = 0;
  final iters = 100000000;
  final sw2 = Stopwatch()..start();
  for (var i = 0; i < iters; i++) {
    state = (state * 1103515245 + 12345) % 2147483648;
    sink = (sink + state) % 2147483648;
  }
  sw2.stop();
  final lcgMs = sw2.elapsedMicroseconds / 1000.0;
  print('lcg(100m): ${lcgMs.toStringAsFixed(2)} ms (result=$state, sink=$sink)');

  // --- 3. SIEVE(10M) ---
  final limit = 10000000;
  final sieve = Uint8List(limit + 1)..fillRange(0, limit + 1, 1);
  sieve[0] = 0;
  sieve[1] = 0;

  final sw4 = Stopwatch()..start();
  for (var i = 2; i * i <= limit; i++) {
    if (sieve[i] == 1) {
      for (var j = i * i; j <= limit; j += i) {
        sieve[j] = 0;
      }
    }
  }

  var primeCount = 0;
  for (var i = 2; i <= limit; i++) {
    if (sieve[i] == 1) {
      primeCount++;
    }
  }
  sw4.stop();
  final sieveMs = sw4.elapsedMicroseconds / 1000.0;
  print('sieve: ${sieveMs.toStringAsFixed(2)} ms (primes=$primeCount)');

  // --- 4. JSON (STDLIB) ---
  final payloadArr = [];
  for (var i = 0; i < 1000; i++) {
    payloadArr.add({
      'id': i,
      'name': 'User_$i',
      'active': true,
      'tags': ['a', 'b']
    });
  }
  final jsonPayload = jsonEncode(payloadArr);

  final sw6 = Stopwatch()..start();
  final data = jsonDecode(jsonPayload) as List;
  final extractedName = data[499]['name'];
  sw6.stop();
  final jsonMs = sw6.elapsedMicroseconds / 1000.0;
  print('json: ${jsonMs.toStringAsFixed(2)} ms (extracted=$extractedName)');
}
