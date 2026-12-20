void main() {
  var s = '';
  final t0 = DateTime.now();

  for (var i = 0; i < 100000; i++) {
    s += 'a';
  }

  final ms = DateTime.now().difference(t0).inMicroseconds / 1000.0;
  print('[10] Str Concat 100k: ${ms.toStringAsFixed(2)} ms (len=${s.length})');
}
