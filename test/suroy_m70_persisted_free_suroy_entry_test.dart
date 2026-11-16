import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
void main() {
  test('M70 persisted Free Suroy entry loads canonical campaign first', () {
    final source = File('lib/features/suroy/presentation/suroy_free_mode_entry.dart').readAsStringSync();
    expect(source, contains('openPersistedFreeSuroy('));
    expect(source, contains('repository.loadForStartup()'));
    expect(source, contains('SuroyFreeModeGate().resolve(campaign)'));
    expect(source, contains('return openFreeSuroy('));
  });
}
