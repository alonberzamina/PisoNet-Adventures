import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M13 screen wires Chapter 20 and aftermath completion', () {
    final s = File('lib/features/suroy/presentation/suroy_endgame_court_screen.dart').readAsStringSync();
    expect(s.contains('commitPostBattleStory()'), isTrue);
    expect(s.contains('completeVictoryAftermath()'), isTrue);
    expect(s.contains("'ENTER CHAPTER 20'"), isTrue);
    expect(s.contains("'COMPLETE CHAPTER 20'"), isTrue);
    expect(s.contains("Key('m13_aftermath_overlay')"), isTrue);
    expect(s.contains("Key('m13_kaptan_farewell')"), isTrue);
  });
}
