import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.15 Suroy exact-hex court has no generic row-major adjacency branch', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('SuroyCourt3x10Foundation.adjacentHexes(hex)'));
    expect(source, isNot(contains('row * _columns + col')));
    expect(source, isNot(contains('final result = <int, Set<int>>{};')));
    expect(source, isNot(contains('static const int _columns = 3')));
    expect(source, isNot(contains('ApprovedCourt3x10Foundation')));
  });
}
