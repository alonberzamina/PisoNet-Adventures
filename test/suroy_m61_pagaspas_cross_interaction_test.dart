import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M61 Pagaspas uses centralized M55 terrain interaction resolver', () {
    final source = File(
      'lib/features/suroy/replay/domain/suroy_replay_court_runtime.dart',
    ).readAsStringSync();

    expect(source, contains('resolvePagaspasTerrain('));
    expect(source, contains('kapre: terrain.kapreState'));
    expect(source, contains('sirena: terrain.sirenaState'));
  });
}
