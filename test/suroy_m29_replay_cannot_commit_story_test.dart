import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_catalog.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_story_objective_campaign_bridge.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_story_objective_runtime_controller.dart';

void main() {
  test('M29 replay objective can never mutate canonical Story flags', () {
    const campaign = SuroyCampaignState(
      campaignId: 'book1',
      currentChapterId: 'chapter_test',
      currentStoryNodeId: 'objective_test',
      storyFlags: <String>{'canonical'},
    );
    const definition = SuroyBook1ObjectiveCatalog.replaySearchSample;
    const runtime = SuroyStoryObjectiveRuntimeController();

    final state = runtime.begin(definition, seed: 4);
    final updated = const SuroyStoryObjectiveCampaignBridge().commit(
      campaign: campaign,
      definition: definition,
      state: state,
    );

    expect(identical(updated, campaign), isTrue);
    expect(updated.storyFlags, <String>{'canonical'});
  });
}
