import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_phase.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_sirena_introduction_progress.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_adventure_hex_map_screen.dart';

Future<void> tick(WidgetTester tester, [int frames = 100]) async {
  for (var frame = 0; frame < frames; frame++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  test('K.10.58.1 introduction acknowledgement is campaign-owned', () {
    const campaign = SuroyCampaignState(
      campaignId: 'suroy_story',
      currentChapterId: 'chapter_17',
      currentStoryNodeId: 'sirena_boss',
      storyFlags: <String>{'preserve.me'},
    );
    final pending = SuroySirenaIntroductionProgress.read(campaign);
    expect(pending.acknowledged, isFalse);
    expect(pending.line, 0);
    final resumed = pending.advance().stamp(campaign);
    expect(SuroySirenaIntroductionProgress.read(resumed).line, 1);
    final stamped = pending.acknowledge().stamp(campaign);
    expect(
      stamped.storyFlags,
      containsAll(<String>{
        'preserve.me',
        SuroySirenaIntroductionProgress.completeFlag,
      }),
    );
    expect(
      SuroySirenaIntroductionProgress.read(stamped).acknowledged,
      isTrue,
    );
    expect(
      () => SuroySirenaIntroductionProgress.read(
        campaign.copyWith(
          storyFlags: const <String>{
            'ch17.sirena.introduction.v2.complete',
          },
        ),
      ),
      throwsFormatException,
    );
  });

  test('K.10.58.1 is a single Court reveal, not cinematic panels', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_sirena_court_introduction.dart',
    ).readAsStringSync();
    expect(source, isNot(contains('PageView')));
    expect(source, isNot(contains('SuroyManananggalCinematic')));
    expect(source, isNot(contains('SuroyTiyanakIntroduction')));
    expect(source, contains('sirena_left_00.png'));
    expect(source, contains("Key('k10584_sirena_silhouette')"));
    expect(source, isNot(contains('figureAsset')));
    expect(
      RegExp("Key\\('k10581_face_sirena'\\)").allMatches(source).length,
      1,
    );
  });

  testWidgets('K.10.58.1 blocks combat until the in-Court reveal is accepted',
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
    await tick(tester);

    expect(
      find.byKey(const Key('k10581_sirena_court_introduction')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('k10581_sirena_title')), findsOneWidget);
    expect(find.text('ASWANG'), findsOneWidget);
    expect(find.byKey(const Key('k10583_sirena_being_message_bubble')),
        findsOneWidget);
    expect(find.byKey(const Key('k10584_sirena_silhouette')), findsOneWidget);
    expect(find.byKey(const Key('k10581_sirena_figure')), findsNothing);
    expect(
      tester
          .widget<SuroyPixelCourt>(find.byType(SuroyPixelCourt))
          .beings
          .where((being) => being.beingId == 'sirena'),
      isEmpty,
    );
    expect(find.byKey(const Key('k32_tiyanak_introduction')), findsNothing);
    expect(find.byKey(const Key('k37_intro')), findsNothing);

    final before = tester.widget<SuroyPixelCombatHud>(
      find.byType(SuroyPixelCombatHud),
    ).round;
    tester.widget<SuroyPixelCombatHud>(
      find.byType(SuroyPixelCombatHud),
    ).onPass!();
    await tick(tester, 8);
    expect(
      tester.widget<SuroyPixelCombatHud>(
        find.byType(SuroyPixelCombatHud),
      ).round,
      before,
    );

    for (var line = 0;
        line < SuroySirenaIntroductionProgress.lineCount;
        line++) {
      await tester.tap(find.byKey(const Key('k10581_face_sirena')));
      await tick(tester, 12);
    }
    await tick(tester, 24);
    expect(
      find.byKey(const Key('k10581_sirena_court_introduction')),
      findsNothing,
    );
    expect((await SharedPreferences.getInstance()).getKeys(), {'sentinel'});

    await tester.pumpWidget(const SizedBox.shrink());
    await tick(tester, 2);
  });
}
