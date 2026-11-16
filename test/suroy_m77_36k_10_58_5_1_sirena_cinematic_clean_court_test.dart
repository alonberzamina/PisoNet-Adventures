import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_phase.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_sirena_introduction_progress.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_adventure_hex_map_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> tick(WidgetTester tester, [int frames = 20]) async {
  for (var frame = 0; frame < frames; frame++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  testWidgets(
      'K.10.58.5.1 hides the Court mesh and keeps dialogue between the bars',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 720);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    SharedPreferences.setMockInitialValues(<String, Object>{
      'sentinel': 'keep',
    });

    await tester.pumpWidget(const MaterialApp(
      home: SuroyAdventureHexMapScreen(
        mapId: 'siquijor',
        storyFacing: true,
        qaPreset: SuroyEndgameQaPreset.canonicalPhase,
        qaCanonicalPhase: SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss,
      ),
    ));
    await tick(tester, 100);

    SuroyPixelCourt court() =>
        tester.widget<SuroyPixelCourt>(find.byType(SuroyPixelCourt));

    expect(court().controls.showHexBorders, isFalse);
    expect(court().controls.showHexNumbers, isFalse);

    for (var line = 0;
        line < SuroySirenaIntroductionProgress.lineCount;
        line++) {
      final topBar = tester.getRect(
        find.byKey(const Key('k10585_sirena_letterbox_top')),
      );
      final bottomBar = tester.getRect(
        find.byKey(const Key('k10585_sirena_letterbox_bottom')),
      );
      final bubble = tester.getRect(
        find.byKey(const Key('k10583_sirena_being_message_bubble')),
      );
      expect(bubble.top, greaterThanOrEqualTo(topBar.bottom));
      expect(bubble.bottom, lessThanOrEqualTo(bottomBar.top));

      await tester.tap(find.byKey(const Key('k10581_face_sirena')));
      await tick(tester, 12);
    }
    await tick(tester, 24);

    expect(court().controls.showHexBorders, isTrue);
    expect(court().controls.showHexNumbers, isFalse);
    expect((await SharedPreferences.getInstance()).getKeys(), {'sentinel'});
  });
}
