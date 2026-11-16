import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_siquijor_return_service.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_encounter_repository.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_encounter_snapshot.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_codec.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_repository.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_exploration_repository.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_repository.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_siquijor_return.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_authored_party.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_exploration_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/data/suroy_player_party_repository.dart';
import 'package:pisonet_adventures/features/suroy/pve/data/suroy_player_party_snapshot.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';

const _factory = SuroyBook1SiquijorReturnFactory();
const _phase = SuroyBook1SiquijorReturnFactory.phase;
const _campaign = SuroyCampaignState(campaignId: 'suroy_story',
  currentChapterId: 'chapter_16', currentStoryNodeId: 'book1_endgame_biringan_hold',
  activeCheckpointId: 'ch16.biringan.manananggal_boss',
  storyFlags: <String>{'ch16.manananggal.defeat_scene.v1.4'});

SuroyPlayerPartyState _party() {
  final fresh = const SuroyBook1EndgameAuthoredParty().ensureBiringanOpening(const SuroyPlayerPartyState());
  return SuroyPlayerPartyState(nextOrdinal: fresh.nextOrdinal, beings: <String, SuroyPlayerBeing>{
    for (final entry in fresh.beings.entries)
      entry.key: entry.value.copyWith(hp: entry.value.hp - 7),
  });
}
SuroyBook1SiquijorReturn _prepare(SuroyPlayerPartyState party) => _factory.prepare(
  campaign: _campaign, party: party,
  exploration: const SuroyBook1ExplorationState(maps: <String, SuroyMapExplorationState>{
    'biringan': SuroyMapExplorationState(mapId: 'biringan', currentHex: 20, discoveredHexes: <int>{1, 20}),
  }), traySignature: 'reached.tray',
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
    destinationParty = await const SuroyPlayerPartyRepository().loadForMap('siquijor');
    destinationRuntime = await const SuroyBook1EndgameRuntimeStateRepository().loadForPhase(_phase.name);
    destinationExploration = await const SuroyExplorationRepository().load();
    if (writes.hit('checkpoint')) throw StateError('Injected checkpoint failure');
    await super.saveCampaign(campaign);
  }
}

void main() {
  for (final failure in <String?>[null, 'party', 'encounter', 'exploration', 'checkpoint']) {
    test('destination prerequisites commit before checkpoint; failure and retry: $failure', () async {
      SharedPreferences.setMockInitialValues(<String,Object>{});
      final party = _party();
      await const SuroyPersistenceRepository().saveCampaign(_campaign);
      await const SuroyPlayerPartyRepository().saveForMap(mapId: 'biringan', traySignature: 'reached.tray', party: party);
      final preferences = await SharedPreferences.getInstance();
      final sourceParty = preferences.getString('${SuroyPlayerPartyRepository.storagePrefix}biringan');
      final writes = _Writes()..fail = failure;
      final campaignWrites = _CampaignWrites(writes);
      final service = SuroyBook1SiquijorReturnService(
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
      expect(campaignWrites.destinationRuntime!.consumedOneShotIds, contains(SuroyBook1SiquijorReturnFactory.oneShotId));
      expect(campaignWrites.destinationExploration!.state.forMap('siquijor').discoveredHexes, _factory.openingMap().discoveredHexes);
      expect((await const SuroyPersistenceRepository().loadCampaign()).value!.activeCheckpointId, 'ch16.siquijor.return');
      expect(preferences.getString('${SuroyPlayerPartyRepository.storagePrefix}biringan'), sourceParty);
    });
  }

}
