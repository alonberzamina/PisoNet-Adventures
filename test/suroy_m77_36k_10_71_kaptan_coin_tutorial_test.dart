import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_encounter_repository.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_codec.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_repository.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_kaptan_coin_tutorial_service.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_repository.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_phase.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_alitaptap_battlefield_reveal.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_balete_coin_discovery_progress.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_balete_coin_discovery.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_kaptan_coin_tutorial_progress.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_revealed_court_refusal_progress.dart';
import 'package:pisonet_adventures/features/suroy/pve/data/suroy_player_party_repository.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/tray/data/suroy_tray_repository.dart';
import 'package:pisonet_adventures/features/suroy/tray/domain/suroy_tray_snapshot.dart';

const _service = SuroyKaptanCoinTutorialService();
const _phase = SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal;
const _party = SuroyPlayerPartyState();

SuroyCampaignState _campaign() =>
    const SuroyRevealedCourtRefusalProgress(line: 10).stamp(
      const SuroyBook1EndgamePhaseCatalog().stampSavepoint(
        campaign: const SuroyCampaignState(
          campaignId: 'suroy_story',
          currentChapterId: 'chapter_18',
          currentStoryNodeId: 'book1_endgame_siquijor_hold',
        ),
        phase: _phase,
      ),
    );

SuroyCampaignState _discoveryCampaign() =>
    const SuroyBaleteCoinDiscoveryProgress(panel: 4).stamp(
      const SuroyBook1EndgamePhaseCatalog().stampSavepoint(
        campaign: const SuroyCampaignState(
          campaignId: 'suroy_story',
          currentChapterId: 'chapter_18',
          currentStoryNodeId: 'book1_endgame_siquijor_hold',
        ),
        phase: _phase,
      ),
    );

SuroyBook1EndgameDecodedRuntimeState _runtime(String signature) =>
    SuroyBook1EndgameDecodedRuntimeState(
      canonicalPhaseId: _phase.name,
      mapId: 'siquijor', traySignature: signature,
      objective: null, pressure: null, pveRuntime: null,
      combatTurn: null, pveStatus: null, book1BossSkill: null,
      aswangSkill: null, tikbalangSkill: null, kapreSkill: null,
      playerManananggalSkill: null, sirenaSkill: null,
      endgameActionsRemaining: 0,
      consumedOneShotIds: const <String>{
        SuroyBook1AlitaptapBattlefieldRevealFactory.oneShotId,
        SuroyBook1BaleteCoinDiscoveryFactory.oneShotId,
      },
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  test('The story Coin uses one reserved slot and a strict cursor', () {
    final full = SuroyTraySnapshot(coinQuantities: <String, int>{
      'being:aswang': 12,
    });
    final granted = full.withQuantity(
      SuroyKaptanCoinTutorialProgress.coinKey, 1,
    );
    expect(granted.isWithinCapacity, isTrue);
    expect(granted.totalCount, 13);
    expect(granted.withQuantity(
      SuroyKaptanCoinTutorialProgress.coinKey, 2,
    ).isWithinCapacity, isFalse);
    expect(SuroyTraySnapshot.fromJson(granted.toJson()).signature,
        granted.signature);
    var campaign = _campaign();
    for (var i = 0; i <= 4; i++) {
      final progress = SuroyKaptanCoinTutorialProgress(i);
      campaign = progress.stamp(campaign);
      expect(SuroyKaptanCoinTutorialProgress.read(campaign)?.step, i);
      expect(progress.armed, i == 4);
    }
    expect(() => const SuroyKaptanCoinTutorialProgress(4).advance(),
        throwsStateError);
  });

  test('Grant rekeys all saved owners and resumes every confirmed step',
      () async {
    // The Coin is placed in the HUD immediately after discovery, before the
    // Boy and Nanai finish their revealed-Court conversation.
    final campaign = _discoveryCampaign();
    final tray = SuroyTraySnapshot(coinQuantities: <String, int>{
      'being:aswang': 12,
    });
    final runtime = _runtime(tray.signature);
    await const SuroyPersistenceRepository().saveCampaign(campaign);
    expect((await const SuroyTrayRepository().saveAtCheckpoint(
      snapshot: tray, campaign: campaign,
    )).saved, isTrue);
    expect(await const SuroyPlayerPartyRepository().saveForMap(
      mapId: 'siquijor', traySignature: tray.signature, party: _party,
    ), isTrue);
    expect(await const SuroyBook1EndgameRuntimeStateRepository().saveRuntime(
      canonicalPhaseId: runtime.canonicalPhaseId, mapId: runtime.mapId,
      traySignature: runtime.traySignature,
      consumedOneShotIds: runtime.consumedOneShotIds,
    ), isTrue);

    final granted = await _service.grant(
      campaign: campaign, tray: tray, party: _party, runtime: runtime,
    );
    expect(granted.quantityFor(SuroyKaptanCoinTutorialProgress.coinKey), 1);
    expect((await const SuroyTrayRepository().load()).signature,
        granted.signature);
    expect((await const SuroyPlayerPartyRepository().loadForMap('siquijor'))
        ?.traySignature, granted.signature);
    expect((await const SuroyBook1EndgameRuntimeStateRepository()
        .loadForPhase(_phase.name))?.traySignature, granted.signature);
    var saved = (await const SuroyPersistenceRepository().loadCampaign()).value!;
    expect(SuroyKaptanCoinTutorialProgress.read(saved)?.step, 0);
    expect(SuroyRevealedCourtRefusalProgress.read(saved).complete, isFalse);
    for (var i = 1; i <= 4; i++) {
      saved = await _service.advance(campaign: saved, tray: granted);
      expect(SuroyKaptanCoinTutorialProgress.read(
        (await const SuroyPersistenceRepository().loadCampaign()).value!,
      )?.step, i);
    }
    expect(granted.quantityFor(SuroyKaptanCoinTutorialProgress.coinKey), 1);
  });

  test('Interrupted grant restores all four previous raw snapshots', () async {
    final prefs = await SharedPreferences.getInstance();
    final keys = <String>[
      SuroyPersistenceKeys.campaign,
      SuroyTrayRepository.storageKey,
      const SuroyPlayerPartyRepository().storageKeyForMap('siquijor'),
      SuroyBook1EndgameEncounterRepository.storageKeyForPhase(_phase.name),
    ];
    final before = <String, String?>{
      for (final key in keys) key: 'previous:$key',
    };
    for (final key in keys) {
      await prefs.setString(key, before[key]!);
    }
    await prefs.setString(SuroyKaptanCoinTutorialService.journalKey,
        jsonEncode(<String, Object>{'version': 1, 'before': before}));
    for (final key in keys) {
      await prefs.setString(key, 'partial:$key');
    }
    await _service.recover();
    for (final key in keys) {
      expect(prefs.getString(key), before[key]);
    }
    expect(prefs.containsKey(SuroyKaptanCoinTutorialService.journalKey),
        isFalse);
  });
}
