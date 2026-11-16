import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_repository.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_endgame_prototype.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_story_entry.dart';

void main() {
  test('M15 no saved campaign stays on existing journey path', () {
    final decision = const SuroyStoryEntryResolver().resolve(
      const SuroyStartupRestore(
        campaign: null,
        endgameCheckpoint: null,
      ),
    );
    expect(decision.kind, SuroyStoryEntryKind.currentJourney);
  });

  test('M15 valid persisted pre-Tribute checkpoint enters endgame', () {
    final orchestrator = SuroyEndgamePrototypeOrchestrator.create();
    final state = orchestrator.state;
    final checkpoint = SuroyEndgameCheckpoint(
      id: state.checkpointId,
      campaign: state.campaign,
      encounter: state.encounter,
    );

    final decision = const SuroyStoryEntryResolver().resolve(
      SuroyStartupRestore(
        campaign: state.campaign,
        endgameCheckpoint: checkpoint,
      ),
    );

    expect(decision.kind, SuroyStoryEntryKind.endgame);
    expect(decision.checkpoint, isNotNull);
  });
}
