import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_codec.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_balete_coin_discovery_progress.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_alitaptap_battlefield_reveal.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_balete_coin_discovery.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_authored_party.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_phase.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_exploration_state.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure_engine.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_balete_coin_discovery_cinematic.dart';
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

const _factory = SuroyBook1BaleteCoinDiscoveryFactory();

SuroyCampaignState _campaign() =>
    const SuroyBook1EndgamePhaseCatalog().stampSavepoint(
      campaign: const SuroyCampaignState(
        campaignId: 'suroy_story',
        currentChapterId: 'chapter_18',
        currentStoryNodeId: 'book1_endgame_siquijor_hold',
      ),
      phase: SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal,
    );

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
    traySignature: 'k69.tray',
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
  test('K69 cursor is strict, singular and resumable on all four panels', () {
    var campaign = _campaign();
    for (var panel = 0;
        panel < SuroyBaleteCoinDiscoveryProgress.panelCount;
        panel++) {
      final progress = SuroyBaleteCoinDiscoveryProgress.read(campaign);
      expect(progress.panel, panel);
      expect(progress.complete, isFalse);
      campaign = progress.advance().stamp(campaign);
    }
    expect(SuroyBaleteCoinDiscoveryProgress.read(campaign).complete, isTrue);
    expect(
      campaign.storyFlags.where(
        (flag) => flag.startsWith(SuroyBaleteCoinDiscoveryProgress.prefix),
      ),
      hasLength(1),
    );
  });

  test('K69 preserves all owners and consumes only after panel four', () {
    var campaign = _campaign();
    final party = _party();
    var runtime = _runtime();
    final originalPve = runtime.pveRuntime;
    final originalTurn = runtime.combatTurn;
    for (var panel = 0; panel < 4; panel++) {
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
      expect(next.runtime.endgameActionsRemaining, 3);
      campaign = next.campaign;
      runtime = next.runtime;
      expect(
        runtime.consumedOneShotIds.contains(
          SuroyBook1BaleteCoinDiscoveryFactory.oneShotId,
        ),
        panel == 3,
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
    expect(
      () => _factory.advance(
        campaign: campaign,
        party: party,
        runtime: runtime,
        exploration: _exploration,
      ),
      throwsStateError,
    );
  });

  test('K69 presentation locks exact order and defers grant and Tribute', () {
    expect(SuroyBaleteCoinDiscoveryCinematic.panelAssets, hasLength(4));
    for (final asset in SuroyBaleteCoinDiscoveryCinematic.panelAssets) {
      final file = File(asset);
      expect(file.existsSync(), isTrue, reason: 'Missing cinematic: $asset');
      expect(file.lengthSync(), greaterThan(1_000_000));
      final bytes = file.readAsBytesSync();
      final data = ByteData.sublistView(Uint8List.fromList(bytes));
      expect(data.getUint32(16), 1672, reason: '$asset width changed');
      expect(data.getUint32(20), 941, reason: '$asset height changed');
    }
    expect(SuroyBaleteCoinDiscoveryCinematic.captions, hasLength(4));
    expect(SuroyBaleteCoinDiscoveryCinematic.captions[0],
        contains('searches inside'));
    expect(SuroyBaleteCoinDiscoveryCinematic.captions[1],
        contains('old pouch'));
    expect(SuroyBaleteCoinDiscoveryCinematic.captions[2],
        contains('single Gold Kaptan Coin'));
    expect(SuroyBaleteCoinDiscoveryCinematic.captions[3],
        contains('Aswang, Tikbalang, and Duwende'));
    final domain = File(
      'lib/features/suroy/domain/suroy_book1_balete_coin_discovery.dart',
    ).readAsStringSync();
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final cinematic = File(
      'lib/features/suroy/presentation/'
      'suroy_balete_coin_discovery_cinematic.dart',
    ).readAsStringSync();
    expect(domain, contains('ch18.cinematic.balete_coin_discovery'));
    expect(domain, contains('Gold Kaptan Coin is shown'));
    expect(screen, contains('SuroyBaleteCoinDiscoveryCinematic('));
    expect(
      screen,
      contains('Coin grant and Tribute remain deferred'),
    );
    expect(cinematic, contains('Image.asset('));
    expect(cinematic, contains('fit: BoxFit.cover'));
    expect(cinematic, isNot(contains('CustomPainter')));
    expect(cinematic, isNot(contains('_OldCoinPouch')));
    expect(cinematic, isNot(contains('ColorFiltered')));
    expect(screen, isNot(contains('SuroyGabaBeingKind.manananggal')));
    expect(screen, isNot(contains('SuroyGabaBeingKind.bakunawa')));
  });
}
