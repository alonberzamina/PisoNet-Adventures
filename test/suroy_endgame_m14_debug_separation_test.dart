import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M14 debug/reset/failure controls remain development-only presentation', () {
    final s = File(
      'lib/features/suroy/presentation/suroy_endgame_court_screen.dart',
    ).readAsStringSync();

    expect(s.contains("Key('m9_reset_action')"), isTrue);
    expect(s.contains("Key('m11_force_failure')"), isTrue);
    expect(s.contains('debugHud &&'), isTrue);
    expect(s.contains("tooltip: 'Developer status'"), isTrue);
  });
}
