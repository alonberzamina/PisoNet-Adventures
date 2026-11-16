import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_climax_encounter.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_climax_gameplay.dart';

void main() {
  test('M11 failure path is deterministic', () {
    const service = SuroyClimaxGameplayService();
    final state = service.begin(
      const SuroyClimaxSession(
        definitionId: 'kaptan_leviathan_climax',
        encounterId: 'leviathan_endgame',
        stage: SuroyClimaxStage.engaged,
        heroStatus: SuroyClimaxActorStatus.engaged,
        opponentStatus: SuroyClimaxActorStatus.engaged,
      ),
    );
    final failed = service.forceFailure(state).state;
    expect(failed.leviathan.phase, SuroyLeviathanPhase.overwhelming);
    expect(failed.resultKind, SuroyClimaxResultKind.failure);
  });
}
