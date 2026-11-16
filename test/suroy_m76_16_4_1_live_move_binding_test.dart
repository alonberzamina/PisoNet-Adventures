import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_court_3x10_foundation.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_exploration_state.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_adventure_hex_map_screen.dart';

void main() {
  testWidgets('M76.16.4.1 copied court MOVE reaches the actual Suroy runtime', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 720);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(const MaterialApp(
      home: SuroyAdventureHexMapScreen(
        mapId: SuroyBook1MapIds.davao,
        storyFacing: true,
        qaPreset: SuroyEndgameQaPreset.davaoOpening,
      ),
    ));
    await tester.pump(const Duration(milliseconds: 200));

    SuroyPixelCourt court() => tester.widget<SuroyPixelCourt>(find.byType(SuroyPixelCourt));
    SuroyPixelCombatHud hud() => tester.widget<SuroyPixelCombatHud>(find.byType(SuroyPixelCombatHud));
    final aswang = court().beings.singleWhere((being) => being.beingId == 'aswang');
    final kapre = court().beings.singleWhere((being) => being.beingId == 'kapre');
    expect(court().controls.canMoveBeing!(kapre.instanceId), isFalse);
    expect(await court().controls.onMoveRequested!(kapre.instanceId, aswang.hex), isFalse);
    expect(court().controls.canMoveBeing!(aswang.instanceId), isTrue);
    // Occupied destinations must be rejected by Suroy without spending MOVE.
    expect(await court().controls.onMoveRequested!(aswang.instanceId, kapre.hex), isFalse);
    await tester.pump();
    expect(court().controls.canMoveBeing!(aswang.instanceId), isTrue);

    final occupied = court().beings.map((being) => being.hex).toSet();
    final target = SuroyCourt3x10Foundation.adjacentHexes(aswang.hex)
        .firstWhere((hex) => !occupied.contains(hex));
    expect(await court().controls.onMoveRequested!(aswang.instanceId, target), isTrue);
    await tester.pump();
    expect(court().beings.singleWhere((being) => being.instanceId == aswang.instanceId).hex, target);
    // Locked Suroy endgame rule: one successful MOVE spends one of the
    // five shared actions, but does not disable this Being's MOVE or ATTACK.
    expect(hud().actionsRemaining, 4);
    expect(hud().moveReady, isTrue);
    expect(hud().attackReady, isTrue);
    expect(court().controls.canMoveBeing!(aswang.instanceId), isTrue);
    expect(hud().leftLabel, 'PARTY');
    expect(hud().rightLabel, 'GABA');
    expect(hud().trayCoins.length, 3);
    expect(hud().trayCoins.any((coin) => coin.coinKey == 'being:kapre'), isFalse);
    expect(find.text('MAYA'), findsNothing);
    expect(find.text('DIEGO'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
