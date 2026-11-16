import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_manananggal_scene_progress.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_manananggal_cinematic.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_siquijor_return.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_phase.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_authored_party.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_exploration_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_story_objective_registry.dart';

void main() {
  test('independent versioned scene cursors preserve unrelated flags and reject ambiguity', () {
    var campaign = const SuroyCampaignState(campaignId: 'suroy_story', currentChapterId: 'chapter_16', currentStoryNodeId: 'book1_endgame_biringan_hold', storyFlags: <String>{'keep'});
    expect(SuroyManananggalSceneProgress.read(campaign, introduction: true), isNull);
    expect(SuroyManananggalSceneProgress.read(campaign, introduction: false)!.panel, 0);
    for (var i=0;i<=4;i++) {
      campaign = SuroyManananggalSceneProgress(introduction: true, panel: i).stamp(campaign);
      expect(SuroyManananggalSceneProgress.read(campaign, introduction: true)!.panel, i);
      expect(campaign.storyFlags.contains('keep'), isTrue);
    }
    campaign = const SuroyManananggalSceneProgress(introduction: false, panel: 2).stamp(campaign);
    expect(SuroyManananggalSceneProgress.read(campaign, introduction: true)!.complete, isTrue);
    expect(SuroyManananggalSceneProgress.read(campaign, introduction: false)!.panel, 2);
    for (final flags in <Set<String>>[
      <String>{'ch16.manananggal.introduction.v1.5'},
      <String>{'ch16.manananggal.introduction.v1.0','ch16.manananggal.introduction.v1.1'},
    ]) {
      expect(() => SuroyManananggalSceneProgress.read(campaign.copyWith(storyFlags: flags), introduction: true), throwsFormatException);
    }
  });

  test('return composes existing owners, preserves party damage/defeat and ends Chapter16', () {
    const factory = SuroyBook1SiquijorReturnFactory();
    var party = const SuroyBook1EndgameAuthoredParty().ensureBiringanOpening(const SuroyPlayerPartyState());
    final aswang = party.activeBeings.singleWhere((b)=>b.kind==SuroyPlayerBeingKind.aswang);
    party = SuroyPlayerPartyState(nextOrdinal: party.nextOrdinal, beings: {
      ...party.beings, aswang.runtimeId: aswang.copyWith(hp: 0, status: SuroyPlayerBeingStatus.defeated),
    });
    var campaign = const SuroyBook1EndgamePhaseCatalog().stampSavepoint(
      campaign: const SuroyCampaignState(campaignId: 'suroy_story', currentChapterId: 'chapter_16', currentStoryNodeId: 'book1_endgame_biringan_hold'),
      phase: SuroyBook1EndgamePhase.ch16BiringanManananggalBoss);
    SuroyBook1SiquijorReturn prepare(Set<String> consumed) => factory.prepare(
      campaign: campaign, party: party, exploration: const SuroyBook1ExplorationState(),
      traySignature: 'test', consumedOneShotIds: consumed);
    expect(() => prepare({}), throwsStateError);
    campaign = const SuroyManananggalSceneProgress(introduction:false, panel:4).stamp(campaign);
    final arrival = prepare({'ch16.teleport.davao_to_biringan'});
    expect(arrival.campaign.activeCheckpointId, 'ch16.siquijor.return');
    expect(arrival.campaign.currentChapterId, 'chapter_16');
    expect(arrival.party.nextOrdinal, party.nextOrdinal);
    for (final original in party.beings.values) {
      final reached = arrival.party.beings[original.runtimeId]!;
      expect(reached.hp, original.hp);
      expect(reached.status, original.status);
      expect(reached.maxHp, original.maxHp);
      expect(reached.kind, original.kind);
    }
    expect(arrival.party.beings[aswang.runtimeId]!.hex, 5);
    expect(arrival.runtime.objective, isNull);
    expect(arrival.runtime.pveRuntime!.enemies, isEmpty);
    expect(arrival.runtime.pveRuntime!.book1Bosses, isEmpty);
    expect(arrival.runtime.consumedOneShotIds, containsAll({'ch16.teleport.davao_to_biringan', SuroyBook1SiquijorReturnFactory.oneShotId}));
    expect(const SuroyBook1StoryObjectiveRegistry().resolve(arrival.campaign), isNull);
    expect(() => prepare({SuroyBook1SiquijorReturnFactory.oneShotId}), throwsStateError);
  });

  testWidgets('scene retains panel on failed save and awaits completion before exit', (tester) async {
    var failSave = true;
    final saved = <int>[];
    await tester.pumpWidget(MaterialApp(home: Builder(builder:(context)=>Scaffold(body: TextButton(
      onPressed:()=>showDialog<bool>(context: context, builder:(_)=>SuroyManananggalCinematic(
        progress: const SuroyManananggalSceneProgress(introduction: true, panel:3),
        saveProgress:(next) async { if(failSave) throw StateError('disk'); saved.add(next.panel); },
      )), child: const Text('OPEN'))))));
    await tester.tap(find.text('OPEN')); await tester.pumpAndSettle();
    expect(find.text('BEGIN BATTLE'), findsOneWidget);
    await tester.tap(find.byKey(const Key('k37_scene_continue'))); await tester.pumpAndSettle();
    expect(find.byKey(const Key('k37_save_error')), findsOneWidget);
    expect(find.text('4 / 4'), findsOneWidget); expect(saved, isEmpty);
    failSave=false;
    await tester.tap(find.byKey(const Key('k37_scene_continue')));
    await tester.pumpAndSettle();
    expect(saved,[4]); expect(find.byKey(const Key('k37_intro')),findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
