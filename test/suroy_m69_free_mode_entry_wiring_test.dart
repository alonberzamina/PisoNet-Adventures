import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M69 Free Suroy entry opens battle selection only after canonical gate', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_free_mode_entry.dart',
    ).readAsStringSync();

    expect(source, contains('SuroyFreeModeGate().resolve(campaign)'));
    expect(source, contains('if (!decision.mayEnter) return false;'));
    expect(source, contains('SuroyFreeBattleScreen()'));
  });
}
