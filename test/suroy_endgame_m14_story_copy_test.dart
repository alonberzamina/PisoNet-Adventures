import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M14 player-facing path removes prototype wording from main HUD', () {
    final s = File(
      'lib/features/suroy/presentation/suroy_story_hud.dart',
    ).readAsStringSync();

    expect(s.contains('PROTOTYPE'), isFalse);
    expect(s.contains('CHAPTER 20'), isTrue);
    expect(s.toUpperCase().contains('FREE SUROY'), isTrue);
    expect(s.contains('TRIBUTE SUMMON'), isTrue);
  });
}
