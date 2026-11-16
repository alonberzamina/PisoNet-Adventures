import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M2.12 projects resources through the local player identity', () {
    final court = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(court, contains('String get _resourceHudPlayerId'));
    expect(court, contains('widget.localDulaSession!.localMatchPlayerId'));
    expect(court, contains('beingCopiesRemaining(resourcePlayerId,id)'));
    expect(court, contains('trapCopiesRemaining(resourcePlayerId,id)'));
    expect(court, contains('powerCopiesRemaining(resourcePlayerId,id)'));
    expect(court, contains("_resourceHudPlayerId=='player_a'"));
    expect(court, contains('_isNetworkCourt && !_resourceHudOwnTurn'));
  });

  test('M2.12 waits for two Court runtimes before host clock authority', () {
    final session = File(
      'lib/features/dula/local/local_dula_lan_session.dart',
    ).readAsStringSync();
    final court = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(session, contains('bool localCourtRuntimeReady = false'));
    expect(session, contains('bool peerCourtRuntimeReady = false'));
    expect(session, contains('bool battleStartAuthorized = false'));
    expect(session, contains("'type': 'courtRuntimeReady'"));
    expect(session, contains("'type': 'courtBattleStart'"));
    expect(session, contains("'type': 'courtClockSync'"));
    expect(session, contains('role != LocalDulaRole.host'));
    expect(court, contains('_LocalDulaIntroOverlay('));
    expect(court, contains('markCourtRuntimeReady()'));
    expect(court, contains('publishClockSync('));
  });

  test('M2.12 applies the final defender-device feedback policy', () {
    final court = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(court, isNot(contains('companionVisible:')));
    expect(court, contains('_pendingAttack!.area==AreaPattern.single ||'));
    expect(court, contains('_pendingAttack!.damage>=20'));
    expect(court, contains('deviceArt(tint:const Color(0xFF78F0C2))'));
    expect(court, isNot(contains("text:'GUARDIAN VEIL · BLOCKED'")));
    expect(court, isNot(contains('final diamond=Path()')));
  });
}
