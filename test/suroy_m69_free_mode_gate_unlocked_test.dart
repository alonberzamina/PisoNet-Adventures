import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_free_mode_gate.dart';

void main() {
  test('M69 Free Suroy unlock requires completed Story plus unlock flag', () {
    const campaign = SuroyCampaignState(
      campaignId: 'book1',
      currentChapterId: 'chapter_20',
      currentStoryNodeId: 'epilogue',
      campaignCompleted: true,
      freeSuroyUnlocked: true,
    );
    final decision = const SuroyFreeModeGate().resolve(campaign);
    expect(decision.mayEnter, isTrue);
    expect(decision.access, SuroyFreeModeAccess.unlocked);
  });
}
