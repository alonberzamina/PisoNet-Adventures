import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/b2_35_gameplay_migration_lab_screen.dart';

void main() {
  test('AI-M3 migration wrapper carries AI identity and deterministic seed', () {
    const screen = B235GameplayMigrationLabScreen(
      battleTray: {'being:aswang': 2},
      courtId: 'siquijor_01',
      aiPlayerId: 'player_b',
      aiSeed: 3102,
    );
    expect(screen.aiPlayerId, 'player_b');
    expect(screen.aiSeed, 3102);
    expect(screen.courtId, 'siquijor_01');
    expect(screen.battleTray['being:aswang'], 2);
  });

  test('AI-M3 Match Setup routes selected tray and Court to New Court', () {
    final source = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();
    expect(source, contains('B235GameplayMigrationLabScreen('));
    expect(source, contains('battleTray:Map<String,int>.from(state.tray)'));
    expect(source, contains('courtId:selectedCourtId'));
    expect(source, contains("widget.duelist=='MAYA'?'player_a':'player_b'"));
    expect(source, contains('B1ForestTerrainPrototypeScreen.clearSavedDulaSession()'));
  });

  test('AI-M3 New Court guards input and revalidates delayed decisions', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(source, contains("_aiStatusText='\$_aiName IS DECIDING…'"));
    expect(source, contains('expectedTurnSequence:decision.turnSequence'));
    expect(source, contains('if(_paused || _isAiTurn ||'));
    expect(source, contains('if(match.matchOver && match.winnerPlayerId!=null)'));
    expect(source, contains("key:const ValueKey('dula-ai-runtime-status')"));
  });
}
