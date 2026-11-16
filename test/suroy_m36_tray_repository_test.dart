import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/tray/data/suroy_tray_repository.dart';
import 'package:pisonet_adventures/features/suroy/tray/domain/suroy_tray_snapshot.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('M36 Suroy tray persists under its own storage key', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    const repository = SuroyTrayRepository();
    const campaign = SuroyCampaignState(
      campaignId: 'book1',
      currentChapterId: 'chapter',
      currentStoryNodeId: 'node',
      activeCheckpointId: 'safe_checkpoint',
    );
    const tray = SuroyTraySnapshot(
      coinQuantities: <String, int>{'being:aswang': 1},
    );

    final saved = await repository.saveAtCheckpoint(
      snapshot: tray,
      campaign: campaign,
    );
    final restored = await repository.load();

    expect(saved.status, SuroyTraySaveStatus.saved);
    expect(restored.coinQuantities, tray.coinQuantities);
    expect(SuroyTrayRepository.storageKey, 'pisonet.suroy.tray.v1');
  });
}
