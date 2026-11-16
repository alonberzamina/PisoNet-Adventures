import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pisonet_adventures/features/suroy/data/suroy_book1_kaptan_climax_handoff_service.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_repository.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_phase.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_adventure_hex_map_screen.dart';

void main() {
  testWidgets('Chapter 19 QA remains on the live Court after tribute',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 720);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    SharedPreferences.setMockInitialValues(<String, Object>{
      'qa.sentinel': 'unchanged',
    });

    await tester.pumpWidget(const MaterialApp(
      home: SuroyAdventureHexMapScreen(
        mapId: 'siquijor',
        storyFacing: true,
        qaPreset: SuroyEndgameQaPreset.canonicalPhase,
        qaCanonicalPhase:
            SuroyBook1EndgamePhase.ch19KaptanTributeCinematic,
      ),
    ));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byKey(const Key('k1072_begin_live_climax')), findsNothing);
    expect(find.byKey(const Key('k1072_live_climax_objective')), findsNothing);
    expect(find.byKey(const Key('k1072_live_survive_round')), findsNothing);
    expect(find.byKey(const Key('k1068_gaba_bakunawa_staging')),
        findsOneWidget);
    expect(find.byKey(const Key('k1072_kaptan_live_court_arrival')),
        findsOneWidget);
    expect(find.byKey(const Key('k10585_suroy_bottom_hud')),
        findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), <String>{'qa.sentinel'});
    expect(prefs.getString('qa.sentinel'), 'unchanged');
    expect(prefs.containsKey(SuroyPersistenceKeys.campaign), isFalse);
    expect(prefs.containsKey(SuroyBook1KaptanClimaxHandoffService.storageKey),
        isFalse);
  });
}
