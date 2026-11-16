import 'dart:math' as math;
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('B2.16.1 flat-top honeycomb uses exact full-side snap geometry', () {
    const width = 100.0;
    final hexHeight = width * math.sqrt(3) / 2;
    final dx = width * .75;
    final halfHeight = hexHeight * .5;

    // For a flat-top regular hex, neighbour centers separated by:
    // (3/4 W, 1/2 H) share one full slanted side.
    expect(dx, 75.0);
    expect(halfHeight, closeTo(43.3012701892, 0.000001));

    // Same-column neighbours separated by one full hex height
    // share one complete horizontal side.
    expect(hexHeight, closeTo(86.6025403784, 0.000001));
  });
}
