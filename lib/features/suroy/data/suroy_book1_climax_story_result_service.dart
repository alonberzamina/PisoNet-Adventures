import 'package:shared_preferences/shared_preferences.dart';

import '../domain/suroy_book1_climax_story_result.dart';
import '../domain/suroy_campaign_state.dart';
import '../tray/data/suroy_tray_repository.dart';
import '../tray/domain/suroy_tray_snapshot.dart';
import 'suroy_book1_kaptan_climax_handoff_service.dart';
import 'suroy_persistence_codec.dart';
import 'suroy_persistence_repository.dart';

/// Story result is a single atomic campaign write. The complete live battle
/// snapshot and the earlier Tribute receipt remain available for recovery.
class SuroyBook1ClimaxStoryResultService {
  const SuroyBook1ClimaxStoryResultService();

  Future<SuroyCampaignState> commitVictory({
    required SuroyCampaignState campaign,
    required SuroyTraySnapshot tray,
  }) async {
    final stored =
        (await const SuroyPersistenceRepository().loadCampaign()).value;
    if (stored == null ||
        stored.activeCheckpointId != campaign.activeCheckpointId ||
        stored.currentChapterId != campaign.currentChapterId ||
        (await const SuroyTrayRepository().load()).signature != tray.signature) {
      throw StateError('The live climax checkpoint changed.');
    }
    final battle = await const SuroyBook1KaptanClimaxHandoffService().load(
      campaign: stored, tray: tray,
    );
    if (battle == null) {
      throw StateError('The final-battle result is unavailable.');
    }
    final next = const SuroyBook1ClimaxStoryResultFactory().commitVictory(
      campaign: stored, battle: battle,
    );
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(SuroyPersistenceKeys.campaign,
        const SuroyPersistenceCodec().encodeCampaign(next))) {
      throw StateError('Chapter 20 could not be saved.');
    }
    return next;
  }
}
