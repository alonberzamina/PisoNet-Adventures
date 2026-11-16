import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_phase.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_nanai_cues.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_adventure_hex_map_screen.dart';

const _phase = SuroyBook1EndgamePhase.ch16BiringanManananggalBoss;
final _hint = const SuroyBook1EndgameNanaiCues().messageFor(_phase);
SuroyPixelCombatHud _hud(WidgetTester tester) => tester.widget<SuroyPixelCombatHud>(
    find.byType(SuroyPixelCombatHud, skipOffstage: false));
Future<void> _tick(WidgetTester tester, [int frames = 12]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}
void main() {
  for (final canonical in [false, true]) {
    testWidgets('K43 $canonical Nanai opens after all panels, never over artwork', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 450));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys();
      await tester.pumpWidget(MaterialApp(home: SuroyAdventureHexMapScreen(
        mapId: 'biringan', storyFacing: true,
        qaPreset: canonical ? SuroyEndgameQaPreset.canonicalPhase : SuroyEndgameQaPreset.biringanManananggalReveal,
        qaCanonicalPhase: canonical ? _phase : null,
      )));
      await _tick(tester, 55);
      expect(find.byKey(const Key('k37_intro')), findsOneWidget);
      final initialHud = _hud(tester);
      final serial = initialHud.feedbackSerial;
      expect(initialHud.feedbackMessage, isNot(_hint));
      final court = tester.widget<SuroyPixelCourt>(find.byType(SuroyPixelCourt, skipOffstage: false));
      final bodies = {for (final b in court.beings) b.instanceId: (b.hex, b.hp)};
      // Leaving an unfinished scene must not announce completion.
      await tester.tap(find.byKey(const Key('k37_scene_exit')));
      await _tick(tester);
      expect(_hud(tester).feedbackSerial, serial);
      expect(find.text(_hint), findsNothing);
      // Pass uses the existing pending-introduction gate to reopen the scene.
      _hud(tester).onPass!();
      await _tick(tester);
      expect(find.byKey(const Key('k37_intro')), findsOneWidget);
      for (var panel = 0; panel < 4; panel++) {
        expect(find.text('${panel + 1} / 4'), findsOneWidget);
        expect(find.textContaining('NANAI:'), findsNothing);
        expect(_hud(tester).feedbackMessage, isNot(_hint));
        await tester.tap(find.byKey(const Key('k37_scene_continue')));
        if (panel == 3) {
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 2));
          expect(_hud(tester).feedbackMessage, isNot(_hint),
              reason: 'The prompt waits for the cinematic reverse fade.');
        }
        await _tick(tester);
      }
      expect(find.byKey(const Key('k37_intro')), findsNothing);
      expect(_hud(tester).feedbackMessage, _hint);
      expect(_hud(tester).feedbackSerial, serial + 1);
      final reached = tester.widget<SuroyPixelCourt>(find.byType(SuroyPixelCourt));
      expect({for (final b in reached.beings) b.instanceId: (b.hex, b.hp)}, bodies);
      expect(_hud(tester).round, initialHud.round);
      expect(_hud(tester).actionsRemaining, initialHud.actionsRemaining);
      await _tick(tester);
      expect(_hud(tester).feedbackSerial, serial + 1);
      expect(prefs.getKeys(), keys);
      await tester.pumpWidget(const SizedBox.shrink());
      await _tick(tester);
      expect(tester.takeException(), isNull);
    });
  }
}
