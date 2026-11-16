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
      'K.10.58.5 letterboxes the live Court and withholds both HUD regions',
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

    expect(find.byKey(const Key('k10585_sirena_letterbox_top')), findsOneWidget);
    expect(
      find.byKey(const Key('k10585_sirena_letterbox_bottom')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('k10585_suroy_top_hud')), findsNothing);
    expect(find.byKey(const Key('k10585_suroy_bottom_hud')), findsNothing);
    expect(
      tester.widget<SuroyPixelCombatHud>(find.byType(SuroyPixelCombatHud))
          .hideChrome,
      isTrue,
    );

    for (var line = 0;
        line < SuroySirenaIntroductionProgress.lineCount;
        line++) {
      await tester.tap(find.byKey(const Key('k10581_face_sirena')));
      await tick(tester, 12);
    }
    await tick(tester, 24);

    expect(find.byKey(const Key('k10585_sirena_letterbox_top')), findsNothing);
    expect(
      find.byKey(const Key('k10585_sirena_letterbox_bottom')),
      findsNothing,
    );
    expect(find.byKey(const Key('k10585_suroy_top_hud')), findsOneWidget);
    expect(find.byKey(const Key('k10585_suroy_bottom_hud')), findsOneWidget);
    expect(
      tester.widget<SuroyPixelCombatHud>(find.byType(SuroyPixelCombatHud))
          .hideChrome,
      isFalse,
    );
    expect((await SharedPreferences.getInstance()).getKeys(), {'sentinel'});
  });
}
