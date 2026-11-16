import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';

void main() {
  test('M6 campaign completion fields default safely and copy independently', () {
    const state = SuroyCampaignState(campaignId: 'c', currentChapterId: 'x', currentStoryNodeId: 'n');
    expect(state.campaignCompleted, isFalse);
    expect(state.epilogueReady, isFalse);
    expect(state.freeSuroyUnlocked, isFalse);
    final updated = state.copyWith(campaignCompleted: true, epilogueReady: true, freeSuroyUnlocked: true);
    expect(updated.campaignCompleted, isTrue);
    expect(updated.epilogueReady, isTrue);
    expect(updated.freeSuroyUnlocked, isTrue);
    expect(state.campaignCompleted, isFalse);
  });
}
