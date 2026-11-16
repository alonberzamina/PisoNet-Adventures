import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_siquijor_siege_arrival_service.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_encounter_repository.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_encounter_snapshot.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_codec.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_repository.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_exploration_repository.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_repository.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_siquijor_siege_arrival.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_siquijor_return.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_authored_party.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_phase.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_exploration_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/data/suroy_player_party_repository.dart';
import 'package:pisonet_adventures/features/suroy/pve/data/suroy_player_party_snapshot.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_turn_state.dart';

const _factory = SuroyBook1SiquijorSiegeFactory();
const _phase = SuroyBook1SiquijorSiegeFactory.phase;
SuroyBook1SiquijorReturn _source() {
  final fresh = const SuroyBook1EndgameAuthoredParty().ensureBiringanOpening(const SuroyPlayerPartyState());
  final party = SuroyPlayerPartyState(nextOrdinal: 41, beings: {
    for (final e in fresh.beings.entries) e.key: e.value.copyWith(
      hp: e.value.kind == SuroyPlayerBeingKind.duwende ? 0 : e.value.hp - 7,
      status: e.value.kind == SuroyPlayerBeingKind.duwende ? SuroyPlayerBeingStatus.defeated : e.value.status),
  });
  return const SuroyBook1SiquijorReturnFactory().buildReturn(
    campaign: const SuroyCampaignState(campaignId: 'suroy_story', currentChapterId: 'chapter_16',
      currentStoryNodeId: 'book1_endgame_biringan_hold', storyFlags: {'keep.flag'}),
    party: party, exploration: const SuroyBook1ExplorationState(),
    traySignature: 'reached.tray', consumedOneShotIds: {'ch16.teleport.davao_to_biringan'});
}
SuroyBook1EndgameDecodedRuntimeState _reached(SuroyBook1SiquijorReturn source) {
  final s = source.runtime;
  return SuroyBook1EndgameDecodedRuntimeState(
    canonicalPhaseId: s.canonicalPhaseId, mapId: s.mapId, traySignature: s.traySignature,
    objective: s.objective, pressure: s.pressure, pveRuntime: s.pveRuntime,
    combatTurn: SuroyPveTurnState(round: 9, usageByBeingId: {
      for (final b in source.party.activeBeings) b.runtimeId: const SuroyPlayerActionUsage(moveUsed: true),
    }), pveStatus: s.pveStatus, book1BossSkill: s.book1BossSkill,
    aswangSkill: s.aswangSkill, tikbalangSkill: s.tikbalangSkill, kapreSkill: s.kapreSkill,
    playerManananggalSkill: s.playerManananggalSkill, sirenaSkill: s.sirenaSkill,
    duwendeSkill: s.duwendeSkill, endgameActionsRemaining: 2, consumedOneShotIds: s.consumedOneShotIds);
}
SuroyBook1SiquijorSiegeArrival _prepare(SuroyBook1SiquijorReturn source) => _factory.prepare(
  campaign: source.campaign, party: source.party, exploration: source.exploration,
  reached: _reached(source), traySignature: 'reached.tray');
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
    destinationParty = await const SuroyPlayerPartyRepository().loadForMap('siquijor');
    destinationRuntime = await const SuroyBook1EndgameRuntimeStateRepository().loadForPhase(_phase.name);
    destinationExploration = await const SuroyExplorationRepository().load();
    if (writes.hit('checkpoint')) throw StateError('Injected checkpoint failure');
    await super.saveCampaign(campaign);
  }
}

void main() {
  test('K47 preserves reached owners and begins only the destination objective', () {
    final source = _source();
    final reached = _reached(source);
    final next = _factory.prepare(campaign: source.campaign, party: source.party,
      exploration: source.exploration, reached: reached, traySignature: 'reached.tray');
    expect(next.party, same(source.party));
    expect(next.exploration, same(source.exploration));
    expect(next.party.nextOrdinal, 41);
    expect(next.party.beings.values.singleWhere((b) => b.kind == SuroyPlayerBeingKind.duwende).isActive, isFalse);
    expect(next.runtime.objective!.heldRounds, 0);
    expect(next.runtime.objective!.round, 9);
    expect(next.runtime.combatTurn, same(reached.combatTurn));
    expect(next.runtime.pveStatus, same(reached.pveStatus));
    expect(next.runtime.aswangSkill, same(reached.aswangSkill));
    expect(next.runtime.tikbalangSkill, same(reached.tikbalangSkill));
    expect(next.runtime.kapreSkill, same(reached.kapreSkill));
    expect(next.runtime.playerManananggalSkill, same(reached.playerManananggalSkill));
    expect(next.runtime.sirenaSkill, same(reached.sirenaSkill));
    expect(next.runtime.duwendeSkill, same(reached.duwendeSkill));
    expect(next.runtime.book1BossSkill, same(reached.book1BossSkill));
    expect(next.runtime.pressure, same(reached.pressure));
    expect(next.runtime.pveRuntime, same(reached.pveRuntime));
    expect(next.runtime.endgameActionsRemaining, 2);
    expect(next.runtime.consumedOneShotIds, reached.consumedOneShotIds);
    expect(next.campaign.currentChapterId, 'chapter_17');
    expect(next.campaign.storyFlags, contains('keep.flag'));
    expect(next.campaign.activeCheckpointId, 'ch17.siquijor.hold_ground');
    expect(source.runtime.objective, isNull);
    expect(_factory.acceptsResume(next.runtime, traySignature: 'wrong'), isFalse);
    expect(_factory.acceptsResume(reached, traySignature: 'reached.tray'), isFalse);
    for (final phase in SuroyBook1EndgamePhase.values) {
      if (phase == SuroyBook1EndgamePhase.ch16SiquijorReturn) continue;
      expect(() => _factory.prepare(campaign: const SuroyBook1EndgamePhaseCatalog()
        .stampSavepoint(campaign: source.campaign, phase: phase), party: source.party,
        exploration: source.exploration, reached: reached, traySignature: 'reached.tray'), throwsStateError);
    }
  });
  for (final failure in <String?>[null, 'party', 'encounter', 'exploration', 'checkpoint']) {
    test('K47 destination commit ordering, retry, guarded load: $failure', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final source = _source();
      await const SuroyPersistenceRepository().saveCampaign(source.campaign);
      final writes = _Writes()..fail = failure;
      final campaignWrites = _CampaignWrites(writes);
      final service = SuroyBook1SiquijorSiegeArrivalService(
        partyRepository: _PartyWrites(writes),
        runtimeRepository: SuroyBook1EndgameRuntimeStateRepository(snapshotRepository: _EncounterWrites(writes)),
        explorationRepository: _ExplorationWrites(writes), campaignRepository: campaignWrites);
      final next = _prepare(source);
      expect(await service.load(traySignature: 'reached.tray'), isNull);
      await expectLater(service.commit(next, isEphemeralQa: true), throwsStateError);
      expect(writes.log, isEmpty);
      if (failure != null) {
        await expectLater(service.commit(next), throwsStateError);
        expect((await const SuroyPersistenceRepository().loadCampaign()).value!.activeCheckpointId,
          source.campaign.activeCheckpointId);
        const stages = ['party', 'encounter', 'exploration', 'checkpoint'];
        expect(writes.log, stages.take(stages.indexOf(failure) + 1).toList());
        writes.fail = null; writes.log.clear();
      }
      await service.commit(next);
      expect(writes.log, ['party', 'encounter', 'exploration', 'checkpoint']);
      expect(campaignWrites.destinationParty!.party.nextOrdinal, 41);
      expect(campaignWrites.destinationRuntime!.canonicalPhaseId, _phase.name);
      expect(campaignWrites.destinationExploration!.state.forMap('siquijor').discoveredHexes,
        source.exploration.forMap('siquijor').discoveredHexes);
      final prefs = await SharedPreferences.getInstance();
      final before = {for (final key in prefs.getKeys()) key: prefs.get(key)};
      final restored = await service.load(traySignature: 'reached.tray');
      expect(restored, isNotNull);
      expect(restored!.combatTurn!.round, 9);
      expect(restored.combatTurn!.usageByBeingId.values.every((u) => u.moveUsed), isTrue);
      expect(restored.endgameActionsRemaining, 2);
      expect(restored.objective!.heldRounds, 0);
      expect(restored.consumedOneShotIds, next.runtime.consumedOneShotIds);
      expect(await service.load(traySignature: 'wrong'), isNull);
      expect(await service.load(traySignature: 'reached.tray', isEphemeralQa: true), isNull);
      await expectLater(service.commit(next), throwsStateError);
      expect({for (final key in prefs.getKeys()) key: prefs.get(key)}, before);
    });
  }
  test('K47 incomplete and corrupt resume snapshots are not replaced with a fresh siege', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    const repository = SuroyBook1EndgameRuntimeStateRepository();
    const service = SuroyBook1SiquijorSiegeArrivalService();
    final next = _prepare(_source());
    expect(await repository.saveRuntime(canonicalPhaseId: _phase.name, mapId: 'siquijor',
      traySignature: 'reached.tray', objective: next.runtime.objective), isTrue);
    expect(await service.load(traySignature: 'reached.tray'), isNull);
    final prefs = await SharedPreferences.getInstance();
    final key = SuroyBook1EndgameEncounterRepository.storageKeyForPhase(_phase.name);
    await prefs.setString(key, '{broken');
    expect(await service.load(traySignature: 'reached.tray'), isNull);
    expect(prefs.getString(key), '{broken');
  });

}
