import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_climax_encounter.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_climax_gameplay.dart';

void main() {
  test('M11 starts deterministic Leviathan climax state', () {
    const session = SuroyClimaxSession(
      definitionId: 'kaptan_leviathan_climax',
      encounterId: 'leviathan_endgame',
      stage: SuroyClimaxStage.engaged,
      heroStatus: SuroyClimaxActorStatus.engaged,
      opponentStatus: SuroyClimaxActorStatus.engaged,
    );
    final state = const SuroyClimaxGameplayService().begin(session);
    expect(state.leviathan.phase, SuroyLeviathanPhase.engaged);
    expect(state.leviathan.anchorHex, 19);
    expect(state.leviathan.visualFootprintHexes, <int>[9, 10, 19, 20, 29, 30]);
    expect(state.kaptanCanAct, isTrue);
  });
}
