void main() {
  var counter = 0;
  final t0 = DateTime.now();

  for (var a = 1; a <= 1000; a++) {
    for (var b = 1; b <= 1000; b++) {
      for (var c = 1; c <= 1000; c++) {
        counter++;
        if (c % 500 == 0) {
          break;
        }
      }
    }
  }

  final ms = DateTime.now().difference(t0).inMicroseconds / 1000.0;
  print('[07] For Break: ${ms.toStringAsFixed(2)} ms (c=$counter)');
}
