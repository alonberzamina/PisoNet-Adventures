import '../../domain/suroy_campaign_state.dart';
import 'suroy_objective_completion_bridge.dart';
import 'suroy_objective_definition.dart';
import 'suroy_objective_engine.dart';

class SuroyStoryObjectiveCampaignBridge {
  const SuroyStoryObjectiveCampaignBridge({
    this.completionBridge = const SuroyObjectiveCompletionBridge(),
  });

  final SuroyObjectiveCompletionBridge completionBridge;

  SuroyCampaignState commit({
    required SuroyCampaignState campaign,
    required SuroyObjectiveDefinition definition,
    required SuroyObjectiveState state,
  }) {
    if (definition.source != SuroyObjectiveSource.book1Story ||
        state.status != SuroyObjectiveStatus.completed) {
      return campaign;
    }

    final completion = completionBridge.resolve(definition, state);
    if (completion.storyFlags.isEmpty) {
      return campaign;
    }

    return campaign.copyWith(
      storyFlags: <String>{
        ...campaign.storyFlags,
        ...completion.storyFlags,
      },
      // Intentionally never update consumedCoinIds here.
      // Ordinary Book 1 objectives cannot sacrifice Beings or consume Coins.
    );
  }
}
