import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_codec.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_balete_coin_discovery_progress.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_alitaptap_battlefield_reveal.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_balete_coin_discovery.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_authored_party.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_phase.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_revealed_court_refusal.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_exploration_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_revealed_court_refusal_progress.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure_engine.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_revealed_court_refusal_dialogue.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_aswang_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_duwende_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_manananggal_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_status_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_turn_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_sirena_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_tikbalang_skill_state.dart';

const _factory = SuroyBook1RevealedCourtRefusalFactory();

SuroyCampaignState _campaign() {
  final base = const SuroyBook1EndgamePhaseCatalog().stampSavepoint(
    campaign: const SuroyCampaignState(
      campaignId: 'suroy_story',
      currentChapterId: 'chapter_18',
      currentStoryNodeId: 'book1_endgame_siquijor_hold',
    ),
    phase: SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal,
  );
  return const SuroyBaleteCoinDiscoveryProgress(panel: 4).stamp(base);
}

SuroyPlayerPartyState _party() =>
    const SuroyBook1EndgameAuthoredParty().ensureSiquijorOpening(
      const SuroyPlayerPartyState(),
    );

SuroyBook1EndgameDecodedRuntimeState _runtime() {
  final party = _party();
  return SuroyBook1EndgameDecodedRuntimeState(
    canonicalPhaseId:
        SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal.name,
    mapId: SuroyBook1MapIds.siquijor,
    traySignature: 'k70.tray.unchanged',
    objective: null,
    pressure: const SuroyObjectivePressureState(),
    pveRuntime: const SuroyPveRuntimeState(),
    combatTurn: SuroyPveTurnState.begin(
      party.activeBeings.map((being) => being.runtimeId),
    ),
    pveStatus: const SuroyPveStatusState(),
    book1BossSkill: const SuroyBook1BossSkillState(),
    aswangSkill: const SuroyAswangSkillState(),
    tikbalangSkill: const SuroyTikbalangSkillState(),
    kapreSkill: const SuroyKapreSkillState(),
    playerManananggalSkill: const SuroyManananggalSkillState(),
    sirenaSkill: const SuroySirenaSkillState(),
    duwendeSkill: const SuroyDuwendeSkillState(),
    endgameActionsRemaining: 3,
    consumedOneShotIds: const <String>{
      SuroyBook1AlitaptapBattlefieldRevealFactory.oneShotId,
      SuroyBook1BaleteCoinDiscoveryFactory.oneShotId,
    },
  );
}

const _exploration = SuroyBook1ExplorationState(
  maps: <String, SuroyMapExplorationState>{
    SuroyBook1MapIds.siquijor: SuroyMapExplorationState(
      mapId: SuroyBook1MapIds.siquijor,
      discoveredHexes: <int>{
        0, 1, 2, 3, 4, 5, 6, 7, 8, 9,
        10, 11, 12, 13, 14, 15, 16, 17, 18, 19,
        20, 21, 22, 23, 24, 25, 26, 27, 28, 29,
      },
    ),
  },
);

void main() {
  test('Revised cursor is singular, strict and resumable across ten lines', () {
    var campaign = _campaign();
    for (var line = 0;
        line < SuroyRevealedCourtRefusalProgress.lineCount;
        line++) {
      final progress = SuroyRevealedCourtRefusalProgress.read(campaign);
      expect(progress.line, line);
      expect(progress.complete, isFalse);
      campaign = progress.advance().stamp(campaign);
    }
    expect(SuroyRevealedCourtRefusalProgress.read(campaign).complete, isTrue);
    expect(
      campaign.storyFlags.where(
        (flag) => flag.startsWith(SuroyRevealedCourtRefusalProgress.prefix),
      ),
      hasLength(1),
    );
    expect(campaign.storyFlags,
        contains('ch18.revealed_court_refusal.v2.10'));
    expect(
      () => SuroyRevealedCourtRefusalProgress.read(_campaign().copyWith(
        storyFlags: <String>{'ch18.revealed_court_refusal.v2.11'},
      )),
      throwsFormatException,
    );
  });

  test('K70 preserves owners and consumes only its final acknowledgement', () {
    var campaign = _campaign();
    final party = _party();
    var runtime = _runtime();
    final originalPve = runtime.pveRuntime;
    final originalTurn = runtime.combatTurn;
    for (var line = 0;
        line < SuroyRevealedCourtRefusalProgress.lineCount;
        line++) {
      final next = _factory.advance(
        campaign: campaign,
        party: party,
        runtime: runtime,
        exploration: _exploration,
      );
      expect(next.party, same(party));
      expect(next.exploration, same(_exploration));
      expect(next.runtime.pveRuntime, same(originalPve));
      expect(next.runtime.combatTurn, same(originalTurn));
      expect(next.runtime.traySignature, 'k70.tray.unchanged');
      expect(next.runtime.endgameActionsRemaining, 3);
      campaign = next.campaign;
      runtime = next.runtime;
      expect(
        runtime.consumedOneShotIds.contains(
          SuroyBook1RevealedCourtRefusalFactory.oneShotId,
        ),
        line == SuroyRevealedCourtRefusalProgress.lineCount - 1,
      );
    }
    expect(
      _factory.isComplete(
        campaign: campaign,
        runtime: runtime,
        exploration: _exploration,
      ),
      isTrue,
    );
  });

  test('The ten approved Tribute lines preserve the Boy and trio choices', () {
    expect(SuroyRevealedCourtRefusalOverlay.dialogue,
        hasLength(SuroyRevealedCourtRefusalProgress.lineCount));
    expect(SuroyRevealedCourtRefusalOverlay.speakers,
        <String>['NANAI', 'BOY', 'NANAI', 'BOY', 'NANAI', 'BOY',
          'ASWANG', 'TIKBALANG', 'DUWENDE', 'BOY']);
    expect(SuroyRevealedCourtRefusalOverlay.dialogue, <String>[
      'The Gold Kaptan Coin can call the ruler of the storm—but the coin alone cannot complete the Tribute.',
      'What else does it need?',
      'Kaptan’s call must be carried by three manifested Beings.',
      'Aswang, Tikbalang, and Duwende… You want me to offer them?',
      'The choice belongs to them—and to you.',
      'No. I won’t sacrifice my friends to summon Kaptan.',
      'You are not giving us away. We are choosing to stand with you.',
      'We survived because none of us stood alone.',
      'Do not silence our choice because you are afraid for us.',
      'I can’t do it. I can’t offer the three of you.',
    ]);
  });

  test('Nanai and Boy use supplied portraits; the trio remains on Court hexes', () {
    for (var line = 0;
        line < SuroyRevealedCourtRefusalProgress.lineCount;
        line++) {
      final asset = SuroyRevealedCourtRefusalOverlay.portraitForLine(line);
      if (line == 0 || line == 2 || line == 4) {
        expect(asset, SuroyRevealedCourtRefusalOverlay.nanaiPortraitAsset);
      } else if (line == 1 || line == 3 || line == 5 || line == 9) {
        expect(asset, SuroyRevealedCourtRefusalOverlay.boyPortraitAsset);
      } else {
        expect(asset, isNull);
      }
    }
    expect(File(SuroyRevealedCourtRefusalOverlay.nanaiPortraitAsset).existsSync(),
        isTrue);
    expect(File(SuroyRevealedCourtRefusalOverlay.boyPortraitAsset).existsSync(),
        isTrue);
  });

  test('Completed old dialogue remains complete; partial old dialogue restarts', () {
    final oldPartial = _campaign().copyWith(storyFlags: <String>{
      ..._campaign().storyFlags,
      'ch18.revealed_court_refusal.v1.5',
    });
    expect(SuroyRevealedCourtRefusalProgress.read(oldPartial).line, 0);
    final first = _factory.advance(
      campaign: oldPartial,
      party: _party(),
      runtime: _runtime(),
      exploration: _exploration,
    );
    expect(first.campaign.storyFlags,
        contains('ch18.revealed_court_refusal.v2.1'));
    expect(first.campaign.storyFlags,
        isNot(contains('ch18.revealed_court_refusal.v1.5')));

    final oldComplete = _campaign().copyWith(storyFlags: <String>{
      ..._campaign().storyFlags,
      'ch18.revealed_court_refusal.v1.9',
    });
    final completedRuntime = _runtime();
    final completed = SuroyBook1EndgameDecodedRuntimeState(
      canonicalPhaseId: completedRuntime.canonicalPhaseId,
      mapId: completedRuntime.mapId,
      traySignature: completedRuntime.traySignature,
      objective: completedRuntime.objective,
      pressure: completedRuntime.pressure,
      pveRuntime: completedRuntime.pveRuntime,
      combatTurn: completedRuntime.combatTurn,
      pveStatus: completedRuntime.pveStatus,
      book1BossSkill: completedRuntime.book1BossSkill,
      aswangSkill: completedRuntime.aswangSkill,
      tikbalangSkill: completedRuntime.tikbalangSkill,
      kapreSkill: completedRuntime.kapreSkill,
      playerManananggalSkill: completedRuntime.playerManananggalSkill,
      sirenaSkill: completedRuntime.sirenaSkill,
      duwendeSkill: completedRuntime.duwendeSkill,
      endgameActionsRemaining: completedRuntime.endgameActionsRemaining,
      consumedOneShotIds: <String>{
        ...completedRuntime.consumedOneShotIds,
        SuroyBook1RevealedCourtRefusalFactory.oneShotId,
      },
    );
    expect(_factory.isComplete(
      campaign: oldComplete,
      runtime: completed,
      exploration: _exploration,
    ), isTrue);
    expect(_factory.canPresent(
      campaign: oldComplete,
      runtime: completed,
      exploration: _exploration,
    ), isFalse);
  });

  test('Court dialogue keeps the found Coin visible and defers Tribute', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final domain = File(
      'lib/features/suroy/domain/suroy_book1_revealed_court_refusal.dart',
    ).readAsStringSync();
    expect(screen, contains('SuroyRevealedCourtRefusalOverlay('));
    expect(screen, contains('SuroyRevealedCourtRefusalFrame('));
    expect(screen, contains('SuroyRevealedCourtRefusalLetterbox('));
    expect(screen, contains('showTrayWhenChromeHidden:'));
    expect(screen, contains('showBattleTray:'));
    expect(screen, contains('_revealedCourtRefusalActive'));
    expect(domain, contains('never begins Tribute or hostile handoff'));
    expect(screen, isNot(contains('SuroyGabaBeingKind.manananggal')));
    expect(screen, isNot(contains('SuroyGabaBeingKind.bakunawa')));
  });
}
