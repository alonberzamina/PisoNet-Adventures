import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_biringan_arrival_service.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_encounter_repository.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_encounter_snapshot.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_codec.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_repository.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_exploration_repository.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_repository.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_biringan_arrival.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_authored_party.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_phase.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_runtime_reconstruction.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_exploration_state.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_biringan_profile.dart';
import 'package:pisonet_adventures/features/suroy/pve/data/suroy_player_party_repository.dart';
import 'package:pisonet_adventures/features/suroy/pve/data/suroy_player_party_snapshot.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_davao_tiyanak_progression.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_duwende_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

const _factory = SuroyBook1BiringanArrivalFactory();
const _phase = SuroyBook1BiringanArrivalFactory.phase;
const _sourcePhase = SuroyBook1EndgamePhase.ch16DavaoTiyanakBoss;
const _campaign = SuroyCampaignState(campaignId: 'suroy_story',
  currentChapterId: 'chapter_16', currentStoryNodeId: 'book1_endgame_davao_hold',
  activeCheckpointId: 'ch16.davao.tiyanak_boss');

SuroyPlayerPartyState _party() {
  final fresh = const SuroyBook1EndgameAuthoredParty().ensureDavaoOpening(const SuroyPlayerPartyState());
  return SuroyPlayerPartyState(nextOrdinal: fresh.nextOrdinal, beings: <String, SuroyPlayerBeing>{
    for (final entry in fresh.beings.entries)
      entry.key: entry.value.copyWith(hp: entry.value.hp - 7),
  });
}
SuroyBook1BiringanArrival _prepare(SuroyPlayerPartyState party) => _factory.prepare(
  campaign: _campaign, party: party,
  exploration: const SuroyBook1ExplorationState(maps: <String, SuroyMapExplorationState>{
    'davao': SuroyMapExplorationState(mapId: 'davao', currentHex: 20, discoveredHexes: <int>{1, 20}),
  }), traySignature: 'reached.tray', objective: SuroyBook1EndgameBiringanProfile.objective,
  consumedOneShotIds: <String>{'ch16.teleport.siquijor_to_davao'},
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
    destinationParty = await const SuroyPlayerPartyRepository().loadForMap('biringan');
    destinationRuntime = await const SuroyBook1EndgameRuntimeStateRepository().loadForPhase(_phase.name);
    destinationExploration = await const SuroyExplorationRepository().load();
    if (writes.hit('checkpoint')) throw StateError('Injected checkpoint failure');
    await super.saveCampaign(campaign);
  }
}

void main() {
  test('only reached separate Tiyanak defeat allows departure', () {
    final party = _party();
    final alive = const SuroyBook1DavaoTiyanakProgression().spawn(pve: const SuroyPveRuntimeState(), party: party);
    final dead = const SuroyPveRuntime().damageBook1Boss(state: alive,
      runtimeId: SuroyBook1DavaoTiyanakProgression.runtimeId, damage: 999);
    expect(_factory.canDepart(sourcePhase: _sourcePhase, pve: dead,
      consumedOneShotIds: <String>{SuroyBook1BiringanArrivalFactory.oneShotId}), isFalse);
    expect(_factory.canDepart(sourcePhase: _sourcePhase, pve: alive), isFalse);
    expect(_factory.canDepart(sourcePhase: _sourcePhase, pve: const SuroyPveRuntimeState()), isFalse);
    for (final phase in SuroyBook1EndgamePhase.values) {
      expect(_factory.canDepart(sourcePhase: phase, pve: dead), phase == _sourcePhase);
    }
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
    expect(arrived.campaign.activeCheckpointId, 'ch16.biringan.arrival');
    expect(arrived.exploration.forMap('davao').discoveredHexes, <int>{1,20});
    expect(arrived.runtime.pveRuntime!.book1Bosses, isEmpty);
    expect(arrived.runtime.pveRuntime!.waves, isEmpty);
    expect(arrived.runtime.pressure!.emittedWaveIds, isEmpty);
    expect(arrived.runtime.objective!.heldRounds, 0);
    expect(arrived.runtime.combatTurn!.round, 1);
    expect(arrived.runtime.endgameActionsRemaining, 5);
    final contract = const SuroyBook1EndgameRuntimeReconstructionCatalog().definitionFor(_phase);
    expect(contract.cooldownPolicy, SuroyBook1EndgameCooldownResumePolicy.resetForFreshPhase);
    expect(arrived.runtime.consumedOneShotIds, <String>{'ch16.teleport.siquijor_to_davao', SuroyBook1BiringanArrivalFactory.oneShotId});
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
      await const SuroyPlayerPartyRepository().saveForMap(mapId: 'davao', traySignature: 'reached.tray', party: party);
      final preferences = await SharedPreferences.getInstance();
      final sourceParty = preferences.getString('${SuroyPlayerPartyRepository.storagePrefix}davao');
      final writes = _Writes()..fail = failure;
      final campaignWrites = _CampaignWrites(writes);
      final service = SuroyBook1BiringanArrivalService(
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
      expect(campaignWrites.destinationRuntime!.consumedOneShotIds, contains(SuroyBook1BiringanArrivalFactory.oneShotId));
      expect(campaignWrites.destinationExploration!.state.forMap('biringan').discoveredHexes, _factory.openingMap().discoveredHexes);
      expect((await const SuroyPersistenceRepository().loadCampaign()).value!.activeCheckpointId, 'ch16.biringan.arrival');
      expect(preferences.getString('${SuroyPlayerPartyRepository.storagePrefix}davao'), sourceParty);
    });
  }

  test('Duwende optional payload round trips cooldowns/shields and rejects malformed fields', () async {
    SharedPreferences.setMockInitialValues(<String,Object>{});
    const skill = SuroyDuwendeSkillState(punsoLastUsedRoundByBeingId: <String,int>{'d': 4},
      tabiTabiLastUsedRoundByBeingId: <String,int>{'d': 5}, tabiTabiShieldByBeingId: <String,int>{'a': 20});
    expect(await const SuroyBook1EndgameRuntimeStateRepository().saveRuntime(
      canonicalPhaseId: _phase.name, mapId: 'biringan', traySignature: 'reached.tray', duwendeSkill: skill), isTrue);
    final restored = (await const SuroyBook1EndgameRuntimeStateRepository().loadForPhase(_phase.name))!;
    expect(SuroyBook1EndgameRuntimeStateCodec.duwendeSkillToJson(restored.duwendeSkill!),
      SuroyBook1EndgameRuntimeStateCodec.duwendeSkillToJson(skill));
    final prefs = await SharedPreferences.getInstance();
    final key = SuroyBook1EndgameEncounterRepository.storageKeyForPhase(_phase.name);
    final json = jsonDecode(prefs.getString(key)!) as Map<String,dynamic>;
    (json['duwendeSkill'] as Map)['tabiTabiShieldByBeingId'] = <String,Object>{'a':'invalid'};
    await prefs.setString(key, jsonEncode(json));
    expect(await const SuroyBook1EndgameRuntimeStateRepository().loadForPhase(_phase.name), isNull);
    json.remove('duwendeSkill');
    await prefs.setString(key, jsonEncode(json));
    expect((await const SuroyBook1EndgameRuntimeStateRepository().loadForPhase(_phase.name))!.duwendeSkill, isNull);
  });
}
