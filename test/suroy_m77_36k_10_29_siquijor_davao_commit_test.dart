import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_davao_arrival_service.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_encounter_repository.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_encounter_snapshot.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_codec.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_repository.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_exploration_repository.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_repository.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_davao_arrival.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_authored_party.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_phase.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_runtime_reconstruction.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_exploration_state.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_davao_profile.dart';
import 'package:pisonet_adventures/features/suroy/pve/data/suroy_player_party_repository.dart';
import 'package:pisonet_adventures/features/suroy/pve/data/suroy_player_party_snapshot.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';

const _factory = SuroyBook1DavaoArrivalFactory();
const _phase = SuroyBook1DavaoArrivalFactory.phase;
const _campaign = SuroyCampaignState(campaignId: 'suroy_story',
  currentChapterId: 'chapter_16', currentStoryNodeId: 'chapter16_siquijor_leviathan',
  activeCheckpointId: 'ch16.siquijor.pre_teleport');

SuroyPlayerPartyState _party() {
  final fresh = const SuroyBook1EndgameAuthoredParty().ensureDavaoOpening(const SuroyPlayerPartyState());
  return SuroyPlayerPartyState(nextOrdinal: fresh.nextOrdinal, beings: <String, SuroyPlayerBeing>{
    for (final entry in fresh.beings.entries)
      entry.key: entry.value.copyWith(hp: entry.value.hp - 7),
  });
}
SuroyBook1DavaoArrival _prepare(SuroyPlayerPartyState party) => _factory.prepare(
  campaign: _campaign, party: party,
  exploration: const SuroyBook1ExplorationState(maps: <String, SuroyMapExplorationState>{
    'siquijor': SuroyMapExplorationState(mapId: 'siquijor', currentHex: 20, discoveredHexes: <int>{1, 20}),
  }), traySignature: 'reached.tray', objective: SuroyBook1EndgameDavaoProfile.objective,
  consumedOneShotIds: const <String>{},
);

class _Writes {
  String? fail;
  final log = <String>[];
  bool hit(String stage) { log.add(stage); return fail == stage; }
}
class _PartyWrites extends SuroyPlayerPartyRepository {
  _PartyWrites(this.writes);
  final _Writes writes;
  @override
  Future<bool> saveForMap({required String mapId, required String traySignature,
    required SuroyPlayerPartyState party}) async {
    if (writes.hit('party')) return false;
    return super.saveForMap(mapId: mapId, traySignature: traySignature, party: party);
  }
}
class _EncounterWrites extends SuroyBook1EndgameEncounterRepository {
  _EncounterWrites(this.writes);
  final _Writes writes;
  @override
  Future<bool> save(SuroyBook1EndgameEncounterSnapshot snapshot) async {
    if (writes.hit('encounter')) return false;
    return super.save(snapshot);
  }
}
class _ExplorationWrites extends SuroyExplorationRepository {
  _ExplorationWrites(this.writes);
  final _Writes writes;
  @override
  Future<void> save(SuroyBook1ExplorationState state) async {
    if (writes.hit('exploration')) throw StateError('Injected exploration failure');
    await super.save(state);
  }
}
class _CampaignWrites extends SuroyPersistenceRepository {
  _CampaignWrites(this.writes);
  final _Writes writes;
  SuroyPlayerPartySnapshot? destinationParty;
  SuroyBook1EndgameDecodedRuntimeState? destinationRuntime;
  SuroyExplorationLoad? destinationExploration;
  @override
  Future<void> saveCampaign(SuroyCampaignState campaign) async {
    destinationParty = await const SuroyPlayerPartyRepository().loadForMap('davao');
    destinationRuntime = await const SuroyBook1EndgameRuntimeStateRepository().loadForPhase(_phase.name);
    destinationExploration = await const SuroyExplorationRepository().load();
    if (writes.hit('checkpoint')) throw StateError('Injected checkpoint failure');
    await super.saveCampaign(campaign);
  }
}

void main() {
  test('departure requires the pre-teleport checkpoint and an unconsumed identity', () {
    for (final phase in SuroyBook1EndgamePhase.values) {
      final campaign = const SuroyBook1EndgamePhaseCatalog().stampSavepoint(campaign: _campaign, phase: phase);
      SuroyBook1DavaoArrival attempt(Set<String> ids) => _factory.prepare(
        campaign: campaign, party: _party(), exploration: const SuroyBook1ExplorationState(),
        traySignature: 'reached.tray', objective: SuroyBook1EndgameDavaoProfile.objective,
        consumedOneShotIds: ids);
      if (phase == SuroyBook1EndgamePhase.ch16SiquijorPreTeleport) {
        expect(attempt(<String>{}).campaign.activeCheckpointId, 'ch16.davao.arrival');
      } else {
        expect(() => attempt(<String>{}), throwsStateError);
      }
      expect(() => attempt(<String>{SuroyBook1DavaoArrivalFactory.oneShotId}), throwsStateError);
    }
  });

  test('unknown one-shot IDs remain rejected before snapshot storage', () async {
    SharedPreferences.setMockInitialValues(<String,Object>{});
    final writes = _Writes();
    final repository = SuroyBook1EndgameRuntimeStateRepository(
      snapshotRepository: _EncounterWrites(writes));
    expect(await repository.saveRuntime(
      canonicalPhaseId: _phase.name, mapId: 'davao', traySignature: 'reached.tray',
      consumedOneShotIds: <String>{'earlier.cinematic'}), isFalse);
    expect(writes.log, isEmpty);
    expect(await repository.loadForPhase(_phase.name), isNull);
  });

  test('landing preserves identity HP defeated membership and ordinal without manifestation', () {
    var party = _party();
    final duwende = party.beings.values.singleWhere((b) => b.kind == SuroyPlayerBeingKind.duwende);
    party = SuroyPlayerPartyState(nextOrdinal: party.nextOrdinal, beings: <String, SuroyPlayerBeing>{
      ...party.beings, duwende.runtimeId: duwende.copyWith(hp: 0, status: SuroyPlayerBeingStatus.defeated),
    });
    final arrived = _prepare(party);
    expect(arrived.party.nextOrdinal, party.nextOrdinal);
    expect(arrived.party.beings.keys, party.beings.keys);
    for (final entry in party.beings.entries) {
      final actual = arrived.party.beings[entry.key]!;
      expect(actual.runtimeId, entry.value.runtimeId);
      expect(actual.hp, entry.value.hp);
      expect(actual.status, entry.value.status);
      expect(actual.attackDamage, entry.value.attackDamage);
      expect(actual.attackRange, entry.value.attackRange);
    }
    expect(arrived.party.beings[duwende.runtimeId]!.isActive, isFalse);
    expect(arrived.party.beings.values.singleWhere((b) => b.kind == SuroyPlayerBeingKind.kapre).hex, 15);
    expect(arrived.campaign.currentChapterId, 'chapter_16');
    expect(arrived.campaign.activeCheckpointId, 'ch16.davao.arrival');
    expect(arrived.exploration.forMap('siquijor').discoveredHexes, <int>{1,20});
    expect(arrived.runtime.pveRuntime!.book1Bosses, isEmpty);
    expect(arrived.runtime.pveRuntime!.waves, isEmpty);
    expect(arrived.runtime.pressure!.emittedWaveIds, isEmpty);
    expect(arrived.runtime.objective!.heldRounds, 0);
    expect(arrived.runtime.combatTurn!.round, 1);
    expect(arrived.runtime.endgameActionsRemaining, 5);
    final contract = const SuroyBook1EndgameRuntimeReconstructionCatalog().definitionFor(_phase);
    expect(contract.cooldownPolicy, SuroyBook1EndgameCooldownResumePolicy.resetForFreshPhase);
    expect(arrived.runtime.consumedOneShotIds, <String>{SuroyBook1DavaoArrivalFactory.oneShotId});
  });

  test('landing rejects a physical collision instead of stacking or respawning allies', () {
    final party = _party();
    final extra = const SuroyPlayerPartyRuntime().manifest(
      state: party, kind: SuroyPlayerBeingKind.tiyanak, hex: 14);
    expect(() => _factory.relocate(extra), throwsStateError);
  });

  for (final failure in <String?>[null, 'party', 'encounter', 'exploration', 'checkpoint']) {
    test('destination prerequisites commit before checkpoint; failure and retry: $failure', () async {
      SharedPreferences.setMockInitialValues(<String,Object>{});
      final party = _party();
      await const SuroyPersistenceRepository().saveCampaign(_campaign);
      await const SuroyPlayerPartyRepository().saveForMap(mapId: 'siquijor', traySignature: 'reached.tray', party: party);
      final preferences = await SharedPreferences.getInstance();
      final sourceParty = preferences.getString('${SuroyPlayerPartyRepository.storagePrefix}siquijor');
      final writes = _Writes()..fail = failure;
      final campaignWrites = _CampaignWrites(writes);
      final service = SuroyBook1DavaoArrivalService(
        partyRepository: _PartyWrites(writes),
        runtimeRepository: SuroyBook1EndgameRuntimeStateRepository(snapshotRepository: _EncounterWrites(writes)),
        explorationRepository: _ExplorationWrites(writes), campaignRepository: campaignWrites,
      );
      final arrival = _prepare(party);
      if (failure != null) {
        await expectLater(service.commit(arrival), throwsStateError);
        expect((await const SuroyPersistenceRepository().loadCampaign()).value!.activeCheckpointId, _campaign.activeCheckpointId);
        const stages = <String>['party','encounter','exploration','checkpoint'];
        expect(writes.log, stages.take(stages.indexOf(failure)+1).toList());
        writes.fail = null;
        writes.log.clear();
      }
      await service.commit(arrival);
      expect(writes.log, <String>['party','encounter','exploration','checkpoint']);
      expect(campaignWrites.destinationParty!.party.beings.keys, party.beings.keys);
      expect(campaignWrites.destinationRuntime!.consumedOneShotIds, contains(SuroyBook1DavaoArrivalFactory.oneShotId));
      expect(campaignWrites.destinationExploration!.state.forMap('davao').discoveredHexes, _factory.openingMap().discoveredHexes);
      expect((await const SuroyPersistenceRepository().loadCampaign()).value!.activeCheckpointId, 'ch16.davao.arrival');
      expect(preferences.getString('${SuroyPlayerPartyRepository.storagePrefix}siquijor'), sourceParty);
    });
  }

}
