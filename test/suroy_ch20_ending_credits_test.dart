import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_codec.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_repository.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_chapter20_ending_progress.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_chapter20_credits.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_story_mode_entry.dart';

void main() {
  test('Court farewell and credits persist exactly and gate completion', () {
    var campaign = const SuroyCampaignState(
      campaignId: 'suroy_story',
      currentChapterId: 'chapter_19',
      currentStoryNodeId: 'chapter_19_kaptan_climax',
    );
    expect(SuroyChapter20FarewellScript.messages.length,
      SuroyChapter20EndingProgress.farewellCount);
    for (var index = 0;
        index < SuroyChapter20EndingProgress.stepCount; index++) {
      final progress = SuroyChapter20EndingProgress.read(campaign);
      expect(progress.step, index);
      expect(progress.inFarewell,
        index < SuroyChapter20EndingProgress.farewellCount);
      expect(progress.creditsComplete, isFalse);
      campaign = progress.advance(campaign);
      campaign = const SuroyPersistenceCodec().decodeCampaign(
        const SuroyPersistenceCodec().encodeCampaign(campaign));
      if (index == SuroyChapter20EndingProgress.farewellCount - 1) {
        campaign = campaign.copyWith(
          currentChapterId: 'chapter_20',
          currentStoryNodeId: 'chapter_20_aftermath');
      }
    }
    expect(SuroyChapter20EndingProgress.read(campaign).creditsComplete, isTrue);
    expect(() => SuroyChapter20EndingProgress.read(campaign)
      .advance(campaign), throwsStateError);
    final legacyChapter20 = campaign.copyWith(storyFlags: const <String>{});
    expect(SuroyChapter20EndingProgress.read(legacyChapter20).step,
      SuroyChapter20EndingProgress.farewellCount);
  });

  testWidgets('all five approved credit illustrations are bundled', (tester) async {
    expect(SuroyChapter20CreditsCatalog.assets.length, 5);
    for (final asset in SuroyChapter20CreditsCatalog.assets) {
      final bytes = await rootBundle.load(asset);
      expect(bytes.lengthInBytes, greaterThan(100000), reason: asset);
    }
  });

  testWidgets('QA credit preview cannot write campaign or unlock Free Suroy',
      (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    const campaign = SuroyCampaignState(
      campaignId: 'suroy_story',
      currentChapterId: 'chapter_19',
      currentStoryNodeId: 'chapter_19_kaptan_climax',
    );
    await tester.pumpWidget(MaterialApp(home: Builder(builder: (context) =>
      FilledButton(onPressed: () => openSuroyChapter20FromCourt(context,
        campaign: campaign, ephemeralQa: true),
        child: const Text('START')))));
    await tester.tap(find.text('START'));
    await tester.pumpAndSettle();
    for (var index = 0; index < 5; index++) {
      expect(find.text('${index + 1} / 5'), findsOneWidget);
      await tester.tap(find.byKey(const Key('ch20_credits_continue')));
      await tester.pumpAndSettle();
    }
    expect(find.text('THE END — BOOK 1'), findsOneWidget);
    expect(find.byKey(const Key('m69_enter_free_suroy')), findsNothing);
    expect((await const SuroyPersistenceRepository().loadCampaign()).value,
      isNull);
  });
}
