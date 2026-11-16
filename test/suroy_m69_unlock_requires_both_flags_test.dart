import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_free_mode_gate.dart';

void main() {
  test('M69 cannot unlock Free Suroy from unlock flag alone', () {
    const campaign = SuroyCampaignState(
      campaignId: 'book1',
      currentChapterId: 'chapter_20',
      currentStoryNodeId: 'aftermath',
      freeSuroyUnlocked: true,
    );
    expect(const SuroyFreeModeGate().resolve(campaign).mayEnter, isFalse);
  });
}
