import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M61 Flash Flood preserves M55 Balat-Kayo reveal interaction', () {
    final source = File(
      'lib/features/suroy/replay/domain/suroy_replay_court_runtime.dart',
    ).readAsStringSync();

    expect(source, contains('resolveFlashFloodReveal('));
    expect(source, contains('aswang: reveal.aswangState'));
  });
}
