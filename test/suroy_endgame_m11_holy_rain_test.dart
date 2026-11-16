import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_climax_encounter.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_climax_gameplay.dart';

void main() {
  test('M11 Holy Rain exposes then defeats Leviathan', () {
    const service = SuroyClimaxGameplayService();
    var state = service.begin(
      const SuroyClimaxSession(
        definitionId: 'kaptan_leviathan_climax',
        encounterId: 'leviathan_endgame',
        stage: SuroyClimaxStage.engaged,
        heroStatus: SuroyClimaxActorStatus.engaged,
        opponentStatus: SuroyClimaxActorStatus.engaged,
      ),
    );
    state = service.act(state, SuroyKaptanClimaxAction.holyRain).state;
    expect(state.leviathan.phase, SuroyLeviathanPhase.exposed);
    state = service.act(state, SuroyKaptanClimaxAction.holyRain).state;
    expect(state.leviathan.phase, SuroyLeviathanPhase.defeated);
    expect(state.resultKind, SuroyClimaxResultKind.victory);
  });
}
