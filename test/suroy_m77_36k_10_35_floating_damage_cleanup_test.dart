import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart';

Future<void> showCourt(WidgetTester tester, {int pulse = 0, int damage = 0,
    bool present = true, String map = 'assets/courts/biringan_court_17.png'}) async {
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: SuroyPixelCourt(
    mapAsset: map,
    beings: <SuroyPixelCourtVisualBeing>[
      if (present) SuroyPixelCourtVisualBeing(
        instanceId: 'ally', beingId: 'tikbalang', ownerId: 'player_a',
        hex: 20, hp: 40, maxHp: 60, summonOnMount: false,
        recoilPulse: pulse, receivedDamage: damage,
      ),
    ],
    controls: SuroyPixelCourtControls(cameraLocked: true, showHexBorders: true,
      showHexNumbers: false, paused: false, round: 1, mayaTurn: true,
      actionsRemaining: 5, showFogOfWar: false, onFeedback: (_) {}),
  ))));
}
void main() {
  testWidgets('Biringan damage expires and unchanged rebuild never replays it', (tester) async {
    await showCourt(tester);
    await showCourt(tester, pulse: 1, damage: 17);
    expect(find.text('-17'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 819));
    expect(find.text('-17'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 2));
    expect(find.text('-17'), findsNothing);
    await showCourt(tester, pulse: 1, damage: 17);
    expect(find.text('-17'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.takeException(), isNull);
  });
  testWidgets('new hit replaces timer including repeated equal damage', (tester) async {
    await showCourt(tester);
    await showCourt(tester, pulse: 1, damage: 17);
    await tester.pump(const Duration(milliseconds: 600));
    await showCourt(tester, pulse: 2, damage: 17);
    await tester.pump(const Duration(milliseconds: 221));
    expect(find.text('-17'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('-17'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.takeException(), isNull);
  });
  testWidgets('mount, removal and disposal do not retain old damage', (tester) async {
    await showCourt(tester, pulse: 7, damage: 17);
    expect(find.text('-17'), findsNothing);
    await showCourt(tester, pulse: 8, damage: 17);
    expect(find.text('-17'), findsOneWidget);
    await showCourt(tester, present: false);
    expect(find.text('-17'), findsNothing);
    await showCourt(tester, pulse: 8, damage: 17);
    expect(find.text('-17'), findsNothing);
    await showCourt(tester, pulse: 9, damage: 17);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
  });
}
