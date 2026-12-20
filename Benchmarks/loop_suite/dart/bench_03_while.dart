void main() {
  var counter = 0;
  var a = 0;
  final t0 = DateTime.now();

  while (a < 1000) {
    var b = 0;
    while (b < 1000) {
      var c = 0;
      while (c < 1000) {
        counter++;
        c++;
      }
      b++;
    }
    a++;
  }

  final ms = DateTime.now().difference(t0).inMicroseconds / 1000.0;
  print('[03] While Up: ${ms.toStringAsFixed(2)} ms (c=$counter)');
}
