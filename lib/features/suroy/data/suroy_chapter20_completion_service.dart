import '../domain/suroy_campaign_state.dart';
import 'suroy_persistence_repository.dart';

/// Completion may be durable even when transient checkpoint cleanup fails.
/// Retry only the identical transaction, never overwrite another campaign.
class SuroyChapter20CompletionService {
  const SuroyChapter20CompletionService({
    this.repository = const SuroyPersistenceRepository(),
  });

  final SuroyPersistenceRepository repository;

  Future<void> commit({
    required SuroyCampaignState expected,
    required SuroyCampaignState completed,
  }) async {
    final stored = (await repository.loadCampaign()).value;
    if (stored == null || stored.campaignId != expected.campaignId ||
        !completed.campaignCompleted || !completed.epilogueReady ||
        !completed.freeSuroyUnlocked ||
        completed.campaignId != expected.campaignId) {
      throw StateError('The saved Chapter 20 result changed.');
    }
    final codec = repository.codec;
    final encoded = codec.encodeCampaign(stored);
    if (encoded == codec.encodeCampaign(expected)) {
      await repository.saveCampaign(completed);
    } else if (encoded != codec.encodeCampaign(completed)) {
      throw StateError('The saved Chapter 20 result changed.');
    }
    await repository.clearEndgameCheckpoint();
  }
}
