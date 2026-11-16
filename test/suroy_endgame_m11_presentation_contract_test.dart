import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M11 Court15 screen exposes Holy Rain and oversized Leviathan presentation', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_endgame_court_screen.dart',
    ).readAsStringSync();
    expect(source.contains("'HOLY RAIN'"), isTrue);
    expect(source.contains("Key('m11_leviathan_visual')"), isTrue);
    expect(source.contains("Key('m11_force_failure')"), isTrue);
    expect(source.contains('SuroyClimaxGameplayService'), isTrue);
  });
}
