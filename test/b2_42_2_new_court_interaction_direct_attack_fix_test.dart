import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('B2.42.2 removes routine field banners and completes direct-player bridge', () {
    final src=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(src.contains('ATTACK · TAP A GLOWING ENEMY'), isFalse);
    expect(src.contains('MOVE · CHOOSE A GLOWING EMPTY HEX'), isFalse);
    expect(src.contains('SUMMON · CHOOSE AN EMPTY HOME HEX'), isFalse);
    expect(src.contains('match.hasPendingReactiveInterception'), isTrue);
    expect(src.contains('match.declineReactiveTrapWindow()'), isTrue);
    expect(src.contains("Text('-1 ♥'"), isFalse);
    expect(src.contains('_DirectAttackGauntletReceiver'), isTrue);
    expect(src.contains('_battleAudio.invalidAction()'), isTrue);
  });

  test('B2.42.2 New Court BGM and SFX foundation are wired', () {
    final court=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    final audio=File('lib/features/dula/presentation/siquijor_battle_audio.dart').readAsStringSync();
    expect(court.contains('_battleAudio.start()'), isTrue);
    expect(audio.contains("AssetSource('audio/siquijor_battle_theme.mp3')"), isTrue);
    expect(audio.contains('Future<void> heartLoss()'), isTrue);
    expect(audio.contains('Future<void> invalidAction()'), isTrue);
  });
}
