void main() {
  var counter = 0;
  var a = 1000;
  final t0 = DateTime.now();

  while (a > 0) {
    var b = 1000;
    while (b > 0) {
      var c = 1000;
      while (c > 0) {
        counter++;
        c--;
      }
      b--;
    }
    a--;
  }

  final ms = DateTime.now().difference(t0).inMicroseconds / 1000.0;
  print('[04] While Down: ${ms.toStringAsFixed(2)} ms (c=$counter)');
}
