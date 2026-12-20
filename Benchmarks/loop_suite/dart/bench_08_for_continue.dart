void main() {
  var counter = 0;
  final t0 = DateTime.now();

  for (var a = 1; a <= 1000; a++) {
    for (var b = 1; b <= 1000; b++) {
      for (var c = 1; c <= 1000; c++) {
        if (c % 2 == 0) {
          continue;
        }
        counter++;
      }
    }
  }

  final ms = DateTime.now().difference(t0).inMicroseconds / 1000.0;
  print('[08] For Continue: ${ms.toStringAsFixed(2)} ms (c=$counter)');
}
