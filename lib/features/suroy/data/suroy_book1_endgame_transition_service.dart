import '../domain/suroy_book1_endgame_transition_bridge.dart';
import '../domain/suroy_campaign_state.dart';
import '../pve/data/suroy_player_party_repository.dart';
import '../pve/domain/suroy_player_party_runtime.dart';
import 'suroy_persistence_repository.dart';

class SuroyBook1EndgameTransitionResult {
  const SuroyBook1EndgameTransitionResult({
    required this.campaign,
    required this.party,
    required this.destinationPartySaved,
  });

  final SuroyCampaignState campaign;
  final SuroyPlayerPartyState party;
  final bool destinationPartySaved;
}

/// Persistence glue for the Davao -> Biringan Story transition.
///
/// Destination party state is persisted first. Campaign progression is only
/// committed after that succeeds, so a failed party save does not strand the
/// Story on Biringan without its active party.
class SuroyBook1EndgameTransitionService {
  const SuroyBook1EndgameTransitionService({
    this.campaignRepository = const SuroyPersistenceRepository(),
    this.partyRepository = const SuroyPlayerPartyRepository(),
    this.bridge = const SuroyBook1EndgameTransitionBridge(),
  });

  final SuroyPersistenceRepository campaignRepository;
  final SuroyPlayerPartyRepository partyRepository;
  final SuroyBook1EndgameTransitionBridge bridge;

  Future<SuroyBook1EndgameTransitionResult> davaoToBiringan({
    required SuroyCampaignState campaign,
    required SuroyPlayerPartyState party,
    required String traySignature,
  }) async {
    if (!bridge.canTransition(campaign)) {
      return SuroyBook1EndgameTransitionResult(
        campaign: campaign,
        party: party,
        destinationPartySaved: false,
      );
    }

    final relocated = bridge.relocateStoryParty(party);
    final saved = await partyRepository.saveForMap(
      mapId: SuroyBook1EndgameTransitionBridge.destinationMapId,
      traySignature: traySignature,
      party: relocated,
    );

    if (!saved) {
      throw StateError(
        'Failed to preserve Suroy party for the Biringan transition.',
      );
    }

    final nextCampaign = bridge.advanceCampaign(campaign);
    await campaignRepository.saveCampaign(nextCampaign);

    // Source state is no longer authoritative after the campaign commit.
    // A stale Davao snapshot is harmless, but clear it when possible.
    await partyRepository.clearForMap(
      SuroyBook1EndgameTransitionBridge.sourceMapId,
    );

    return SuroyBook1EndgameTransitionResult(
      campaign: nextCampaign,
      party: relocated,
      destinationPartySaved: true,
    );
  }
}
