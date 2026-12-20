void main(List<String> args) {
  final pool = <int>{1, 2, 3, 4, 5, 6, 7, 8, 9, 10};
  var counter = 0;
  final t0 = DateTime.now();

  for (var x = 0; x < 100000; x++) {
    for (final el in pool) {
      counter += el + (counter & (args.length ~/ 100));
    }
  }

  final ms = DateTime.now().difference(t0).inMicroseconds / 1000.0;
  print('[06] For Set: ${ms.toStringAsFixed(2)} ms (c=$counter)');
}
