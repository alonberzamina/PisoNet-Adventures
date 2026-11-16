import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_repository.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_endgame_prototype.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_story_entry.dart';

void main() {
  test('M15 refuses endgame when the authoritative checkpoint is unavailable', () {
    final orchestrator = SuroyEndgamePrototypeOrchestrator.create();
    final campaign = orchestrator.state.campaign;

    final decision = const SuroyStoryEntryResolver().resolve(
      SuroyStartupRestore(
        campaign: campaign,
        endgameCheckpoint: null,
        checkpointDiscardReason: 'checkpoint_missing',
      ),
    );

    expect(decision.kind, SuroyStoryEntryKind.recovery);
    expect(decision.entersEndgame, isFalse);
  });
}
