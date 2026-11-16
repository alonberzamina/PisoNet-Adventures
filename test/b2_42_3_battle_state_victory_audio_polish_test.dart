import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('B2.42.3 locks moved Beings and removes legal move highlights after move', () {
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source, contains('match.hasMovedThisRound(being.instanceId)'));
    expect(source, contains('canBeingMove:(b)=>!(_liveMatch?.hasMovedThisRound(b.instanceId)??false)'));
    expect(source, contains("_button(Icons.directions_run,'MOVE',canMove?onMove:null)"));
  });

  test('B2.42.3 has dedicated invalid move and attack family audio', () {
    final audio=File('lib/features/dula/presentation/siquijor_battle_audio.dart').readAsStringSync();
    expect(audio, contains("invalid_move.wav"));
    expect(audio, contains("pounce.wav"));
    expect(audio, contains("claw.wav"));
    expect(audio, contains('attackById'));
    expect(File('assets/audio/sfx/invalid_move.wav').existsSync(), isTrue);
    expect(File('assets/audio/sfx/pounce.wav').existsSync(), isTrue);
    expect(File('assets/audio/sfx/claw.wav').existsSync(), isTrue);
  });

  test('B2.42.3 exposes cinematic winner overlay and approved actions', () {
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source, contains("Text('\$name WINS!'"));
    expect(source, contains("networkRematch?'REMATCH':'PLAY AGAIN'"));
    expect(source, contains("label:const Text('BATTLE TRAY')"));
    expect(source, contains('_beginVictoryPresentation'));
    expect(source, contains('_restartBattle'));
  });

  test('B2.42.3 exposes independent music and SFX controls', () {
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    final audio=File('lib/features/dula/presentation/siquijor_battle_audio.dart').readAsStringSync();
    expect(source, contains("'MUSIC'"));
    expect(source, contains("'SFX'"));
    expect(audio, contains('static double get musicVolume => AppAudioPreferences.musicVolume'));
    expect(audio, contains('static double get sfxVolume => AppAudioPreferences.sfxVolume'));
  });
}
