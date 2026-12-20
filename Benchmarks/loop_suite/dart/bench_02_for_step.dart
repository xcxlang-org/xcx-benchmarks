void main() {
  var counter = 0;
  final t0 = DateTime.now();

  for (var a = 0; a < 999; a += 2) {
    for (var b = 0; b < 999; b += 2) {
      for (var c = 0; c < 999; c += 2) {
        counter++;
      }
    }
  }

  final ms = DateTime.now().difference(t0).inMicroseconds / 1000.0;
  print('[02] For Step: ${ms.toStringAsFixed(2)} ms (c=$counter)');
}
