import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_repository.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_endgame_qa_launcher.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_kaptan_tribute_arrival.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_kaptan_holy_rain_attack.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_revealed_court_refusal_dialogue.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_nanai_tutorial_alitaptap_guide.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart';

void main() {
  testWidgets('Chapter 19 summoned checkpoint opens the playable Court without touching Story',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 720);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    SharedPreferences.setMockInitialValues(<String, Object>{
      'qa.sentinel': 'unchanged',
    });

    await tester.pumpWidget(const MaterialApp(home: SuroyEndgameQaLauncher()));
    await tester.scrollUntilVisible(
      find.text('CH19 - KAPTAN SUMMONED'), 400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('CH19 - KAPTAN SUMMONED'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.byKey(const Key('k1075_kaptan_persistent_aura')), findsOneWidget);
    expect(find.byKey(const Key('k1073_tribute_summon_effect')), findsNothing);
    expect(find.byKey(const Key('k1071_live_gold_coin')), findsNothing);
    expect(find.byKey(const Key('k10585_suroy_bottom_hud')), findsOneWidget);
    expect(find.byKey(const Key('ch19_kaptan_select_court')), findsOneWidget);
    final arrival = tester.widget<SuroyKaptanTributeCourtArrival>(
      find.byType(SuroyKaptanTributeCourtArrival),
    );
    expect(HexEngagementRules.displayNumber(arrival.hex), 22);
    await tester.tap(find.byKey(const Key('ch19_kaptan_select_court')));
    await tester.pump();
    expect(find.byKey(const Key('ch19_kaptan_court_action_ring')), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), <String>{'qa.sentinel'});
    expect(prefs.getString('qa.sentinel'), 'unchanged');
    expect(prefs.containsKey(SuroyPersistenceKeys.campaign), isFalse);
  });

  testWidgets('Chapter 19 QA menu starts with the Coin lesson before Tribute',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 720);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    SharedPreferences.setMockInitialValues(<String, Object>{
      'qa.sentinel': 'unchanged',
    });

    await tester.pumpWidget(const MaterialApp(
      home: SuroyEndgameQaLauncher(),
    ));
    await tester.scrollUntilVisible(
      find.text('CH19 - KAPTAN TRIBUTE'), 400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('CH19 - KAPTAN TRIBUTE'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.byKey(const Key('k10585_suroy_bottom_hud')), findsOneWidget);
    expect(find.byKey(const Key('k1071_live_gold_coin')), findsOneWidget);
    expect(tester.widget<SuroyPixelCombatHud>(
        find.byType(SuroyPixelCombatHud)).tributeTutorialStep, 0);
    expect(find.byKey(const Key('k1072_begin_live_climax')), findsNothing);
    await tester.tap(find.byKey(const Key('k1071_live_gold_coin')));
    await tester.pump();
    expect(tester.widget<SuroyPixelCombatHud>(
        find.byType(SuroyPixelCombatHud)).tributeTutorialStep, 1);
    await tester.longPress(find.byKey(const Key('k1071_live_gold_coin')));
    await tester.pump();
    expect(tester.widget<SuroyPixelCombatHud>(
        find.byType(SuroyPixelCombatHud)).tributeTutorialStep, 2);
    await tester.tap(find.byKey(const Key('k1071_live_tribute_action')));
    await tester.pump();
    expect(find.byKey(const Key('k1073_tribute_select_aswang')), findsOneWidget);
    expect(find.byKey(const Key('k1073_tribute_select_duwende')), findsOneWidget);
    expect(find.byKey(const Key('k1073_tribute_select_tikbalang')), findsOneWidget);
    expect(find.text('OFFER THE COIN'), findsNothing);
    expect(find.byType(SuroyNanaiTutorialAlitaptapGuide), findsNWidgets(3));
    expect(find.byKey(const Key('k1072_begin_live_climax')), findsNothing);
    await tester.tap(find.byKey(const Key('k1073_tribute_select_aswang')));
    await tester.pump();
    expect(find.byType(SuroyNanaiTutorialAlitaptapGuide), findsNWidgets(2));
    expect(find.byKey(const Key('k1072_begin_live_climax')), findsNothing);
    await tester.tap(find.byKey(const Key('k1073_tribute_select_duwende')));
    await tester.pump();
    expect(find.byType(SuroyNanaiTutorialAlitaptapGuide), findsOneWidget);
    expect(find.byKey(const Key('k1072_begin_live_climax')), findsNothing);
    await tester.tap(find.byKey(const Key('k1073_tribute_select_tikbalang')));
    await tester.pump();
    expect(find.byKey(const Key('k1073_tribute_summon_effect')), findsNothing);
    for (final line in SuroyKaptanTributeFarewellOverlay.dialogue) {
      expect(find.text(line), findsOneWidget);
      await tester.tap(find.byKey(const Key('k19_farewell_continue')));
      await tester.pump();
    }
    expect(find.byKey(const Key('k1073_tribute_summon_effect')), findsOneWidget);
    expect(find.byKey(const Key('k1072_begin_live_climax')), findsNothing);
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.byKey(const Key('k1075_kaptan_lightning_strike')),
        findsOneWidget);
    expect(tester.widget<SuroyKaptanTributeCourtArrival>(
      find.byType(SuroyKaptanTributeCourtArrival),
    ).revealProgress, 0);
    await tester.pump(const Duration(milliseconds: 1300));
    final revealing = tester.widget<SuroyKaptanTributeCourtArrival>(
      find.byType(SuroyKaptanTributeCourtArrival),
    );
    expect(revealing.revealProgress, greaterThan(0));
    expect(revealing.revealProgress, lessThan(1));
    await tester.pump(const Duration(milliseconds: 1100));
    expect(find.byKey(const Key('k1073_tribute_summon_effect')), findsNothing);
    expect(find.byKey(const Key('k1075_kaptan_persistent_aura')),
        findsOneWidget);
    expect(find.byKey(const Key('k1072_begin_live_climax')), findsNothing);
    expect(find.byKey(const Key('k1072_live_climax_objective')), findsNothing);
    expect(find.byKey(const Key('k10585_suroy_bottom_hud')), findsOneWidget);
    final arrival = tester.widget<SuroyKaptanTributeCourtArrival>(
      find.byType(SuroyKaptanTributeCourtArrival),
    );
    expect(arrival.hex, SuroyKaptanTributeCourtArrival.arrivalCourtHex);
    expect(HexEngagementRules.displayNumber(arrival.hex), 22);

    await tester.pump();
    expect(find.byKey(const Key('ch19_kaptan_select_court')), findsOneWidget);
    await tester.tap(find.byKey(const Key('ch19_kaptan_select_court')));
    await tester.pump();
    expect(find.byKey(const Key('ch19_kaptan_court_action_ring')),
        findsOneWidget);
    await tester.tap(find.descendant(
      of: find.byKey(const Key('ch19_kaptan_court_action_ring')),
      matching: find.text('ATTACK'),
    ));
    await tester.pump();
    await tester.tap(find.descendant(
      of: find.byKey(const Key('ch19_kaptan_court_action_ring')),
      matching: find.textContaining('HOLY RAIN'),
    ));
    await tester.pump();
    expect(find.byKey(const Key('ch19_kaptan_holy_rain_court_attack')),
        findsOneWidget);
    await tester.pump(const Duration(milliseconds: 2000));
    await tester.pump();
    expect(find.byKey(const Key('ch19_bakunawa_full_water_blast')),
        findsOneWidget);
    await tester.pump(SuroyBakunawaFullWaterBlast.duration);
    await tester.pump();
    expect(find.byKey(const Key('ch19_bakunawa_full_water_blast')),
        findsNothing);
    expect(tester.widget<SuroyPixelCombatHud>(
        find.byType(SuroyPixelCombatHud)).rightStatus,
        contains('HOLY RAIN 1/2'));

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), <String>{'qa.sentinel'});
    expect(prefs.getString('qa.sentinel'), 'unchanged');
    expect(prefs.containsKey(SuroyPersistenceKeys.campaign), isFalse);
  });
}
