import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_free_mode_gate.dart';

void main() {
  test('M69 Free Suroy remains locked before Book 1 completion', () {
    const campaign = SuroyCampaignState(
      campaignId: 'book1',
      currentChapterId: 'chapter_1',
      currentStoryNodeId: 'start',
    );
    final decision = const SuroyFreeModeGate().resolve(campaign);
    expect(decision.mayEnter, isFalse);
    expect(decision.access, SuroyFreeModeAccess.locked);
  });
}
