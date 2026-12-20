const int MOD = 4294967296;
const int N = 1000000;

int add(int a, int b) => (a + b) % MOD;
int mul(int x, int y) => (add(x, y) * 2) % MOD;

String _fmtMs(int microseconds) => (microseconds / 1000.0).toStringAsFixed(3);

void main() {
  // --- 1. CROSS_FUNC 1M ---
  final swCross = Stopwatch()..start();
  var acc = 0;
  for (var i = 0; i < N; i++) {
    acc = mul(acc, 1) % MOD;
  }
  swCross.stop();
  final printAcc = acc >= 2147483648 ? acc - MOD : acc;
  print('cross_func 1M: ${_fmtMs(swCross.elapsedMicroseconds)} ms (acc=$printAcc)');

  // --- 2. INLINE_ARITH 1M ---
  final swInline = Stopwatch()..start();
  var acc2 = 0;
  for (var i = 0; i < N; i++) {
    acc2 = ((acc2 + 1) * 2) % MOD;
  }
  swInline.stop();
  final printAcc2 = acc2 >= 2147483648 ? acc2 - MOD : acc2;
  print('inline_arith 1M: ${_fmtMs(swInline.elapsedMicroseconds)} ms (acc2=$printAcc2)');

  // --- 3. ARRAY ALLOC & TRAVERSE 1M ---
  final swAlloc = Stopwatch()..start();
  final arr = <int>[];
  for (var i = 0; i < N; i++) {
    arr.add(i);
    arr.add(i * 2);
  }
  var total = 0;
  for (var i = 0; i < N; i++) {
    total += arr[2 * i] + arr[2 * i + 1];
  }
  swAlloc.stop();
  print('array_alloc_1m: ${_fmtMs(swAlloc.elapsedMicroseconds)} ms (sum=$total)');
}
