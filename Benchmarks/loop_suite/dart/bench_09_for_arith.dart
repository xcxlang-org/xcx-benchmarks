void main() {
  var acc = 0.0;
  final t0 = DateTime.now();

  for (var a = 1; a <= 1000; a++) {
    for (var b = 1; b <= 1000; b++) {
      acc += (a * b) / 1000.0;
    }
  }

  final ms = DateTime.now().difference(t0).inMicroseconds / 1000.0;
  print('[09] Float Arith: ${ms.toStringAsFixed(2)} ms (acc=$acc)');
}
