import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M26 keeps script hooks out of combat rules', () {
    final story = File('lib/features/suroy/presentation/suroy_bakunawa_story_panels.dart').readAsStringSync();
    final combat = File('lib/features/suroy/domain/suroy_bakunawa_final_battle.dart').readAsStringSync();
    expect(story.contains('KAPTAN'), isTrue);
    expect(story.contains('Bakunawa'), isTrue);
    expect(story.contains('CHAPTER 20'), isTrue);
    expect(combat.contains('CHAPTER 20'), isFalse);
  });
}
