import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_engine.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_snapshot_codec.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';
import 'package:pisonet_adventures/features/dula/local/local_dula_lan_session.dart';
import 'package:pisonet_adventures/features/dula/local/local_dula_match_sync.dart';
import 'package:pisonet_adventures/features/dula/presentation/b1_forest_terrain_prototype_screen.dart';

DulaMatchController _match() => DulaMatchController(
      engine: DulaEngine(),
      ruleset: DulaRuleset.allanDeployment,
      courtDefinition: BibayCourtManifest.byId(HexEngagementRules.courtId),
      beingTrayQuantities: const <String, int>{'aswang': 2, 'duwende': 2},
      trapTrayQuantities: const <String, int>{'snare_wire': 1},
      powerTrayQuantities: const <String, int>{'ipo_ipo': 1},
    );

void main() {
  test('M2.1 Court snapshot preserves exact hex synchronization fields', () {
    final original = _match()
      ..exactHexByBeingInstance['aswang-a'] = 7
      ..selectedTargetHexIndex = 12;
    final restored = DulaMatchSnapshotCodec.decode(
      DulaMatchSnapshotCodec.encode(original),
    );

    expect(restored.exactHexByBeingInstance['aswang-a'], 7);
    expect(restored.selectedTargetHexIndex, 12);
    expect(restored.courtDefinition.id, HexEngagementRules.courtId);
  });

  testWidgets('M2.1 opens the synchronized network Court from revision zero', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final match = _match();
    final encoded = DulaMatchSnapshotCodec.encode(match);
    final session = LocalDulaLanSession()
      ..role = LocalDulaRole.host
      ..phase = LocalDulaPhase.connected
      ..matchSnapshot = LocalDulaAuthoritativeSnapshot(
        revision: 0,
        state: <String, Object?>{
          'courtId': HexEngagementRules.courtId,
          'match': encoded,
          'battleTray': const <String, int>{
            'being:aswang': 2,
            'being:duwende': 2,
            'trap:snare_wire': 1,
            'power:ipo_ipo': 1,
          },
          'currentPlayerId': 'player_a',
          'turnSeconds': 180,
        },
      );
    addTearDown(session.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: B1ForestTerrainPrototypeScreen(
          battleTray: const <String, int>{
            'being:aswang': 2,
            'being:duwende': 2,
            'trap:snare_wire': 1,
            'power:ipo_ipo': 1,
          },
          liveGameplay: true,
          courtId: HexEngagementRules.courtId,
          localDulaSession: session,
          initialNetworkMatchSnapshot: encoded,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.textContaining('LOCAL DULA · MAYA HOST · REV 0'), findsNothing);
    expect(find.textContaining('SYNC ACTIVE'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('M2.1 lobby launches the shared Court and preserves the LAN session', () {
    final lobby = File(
      'lib/features/dula/local/local_dula_lobby_screen.dart',
    ).readAsStringSync();
    final court = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(lobby, contains('DulaMatchSnapshotCodec.encode(match)'));
    expect(lobby, contains('initialNetworkMatchSnapshot: matchJson'));
    expect(lobby, contains('localDulaSession: session'));
    expect(lobby, contains('ENTER SYNCED COURT · REV'));
    expect(court, contains('widget.localDulaSession?.addListener'));
    expect(court, contains('snapshot.revision<=_lastNetworkRevision'));
    expect(court, contains('LocalDulaSyncActionKind.surrender'));
    expect(court, contains('RECONNECT TO THE HOST BEFORE SURRENDERING.'));
    final synchronizedSurrender =
        court.indexOf('LocalDulaSyncActionKind.surrender');
    final standaloneSurrender =
        court.indexOf('_liveMatch?.surrenderCurrentPlayer()');
    expect(synchronizedSurrender, greaterThan(-1));
    expect(standaloneSurrender, greaterThan(synchronizedSurrender));
    expect(court, isNot(contains('bool get _isInputLocked')));
  });
}
