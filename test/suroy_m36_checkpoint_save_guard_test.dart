import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/tray/data/suroy_tray_repository.dart';
import 'package:pisonet_adventures/features/suroy/tray/domain/suroy_tray_snapshot.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('M36 Suroy tray cannot be changed away from a safe checkpoint', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    const repository = SuroyTrayRepository();
    const campaign = SuroyCampaignState(
      campaignId: 'book1',
      currentChapterId: 'chapter',
      currentStoryNodeId: 'node',
    );

    final result = await repository.saveAtCheckpoint(
      snapshot: const SuroyTraySnapshot(
        coinQuantities: <String, int>{'being:aswang': 1},
      ),
      campaign: campaign,
    );

    expect(result.status, SuroyTraySaveStatus.checkpointRequired);
    expect(
      (await SharedPreferences.getInstance())
          .containsKey(SuroyTrayRepository.storageKey),
      isFalse,
    );
  });
}
