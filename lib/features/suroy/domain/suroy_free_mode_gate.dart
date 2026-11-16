import 'suroy_campaign_state.dart';

enum SuroyFreeModeAccess {
  locked,
  unlocked,
}

class SuroyFreeModeGateDecision {
  const SuroyFreeModeGateDecision({
    required this.access,
    required this.message,
  });

  final SuroyFreeModeAccess access;
  final String message;

  bool get mayEnter => access == SuroyFreeModeAccess.unlocked;
}

/// Canonical gate between first-play Book 1 Story and replayable Free Suroy.
///
/// The campaign state remains authoritative. Replay itself does not mutate
/// Story completion and cannot unlock this gate.
class SuroyFreeModeGate {
  const SuroyFreeModeGate();

  SuroyFreeModeGateDecision resolve(SuroyCampaignState campaign) {
    if (campaign.freeSuroyUnlocked && campaign.campaignCompleted) {
      return const SuroyFreeModeGateDecision(
        access: SuroyFreeModeAccess.unlocked,
        message: 'Book 1 complete. Free Suroy is available.',
      );
    }

    return const SuroyFreeModeGateDecision(
      access: SuroyFreeModeAccess.locked,
      message: 'Complete Book 1 Story Mode to unlock Free Suroy.',
    );
  }
}
