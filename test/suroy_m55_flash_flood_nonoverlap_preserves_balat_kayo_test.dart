import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_aswang_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_cross_being_interaction_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';

void main() {
  test('M55 non-overlapping Flash Flood does not reveal Balat-Kayo', () {
    const aswang = SuroyPlayerBeing(
      runtimeId: 'aswang',
      kind: SuroyPlayerBeingKind.aswang,
      hex: 2,
      maxHp: 50,
      hp: 50,
      attackDamage: 36,
      attackRange: 1,
    );
    final state = const SuroyAswangSkillState().activateBalatKayo('aswang', 4);

    final result = const SuroyCrossBeingInteractionRuntime()
        .resolveFlashFloodReveal(
      partyState: const SuroyPlayerPartyState(
        beings: <String, SuroyPlayerBeing>{'aswang': aswang},
      ),
      aswangState: state,
      floodHexes: const <int>{9, 10, 11},
    );

    expect(result.revealedBeingIds, isEmpty);
    expect(result.aswangState.isBalatKayoActive('aswang'), isTrue);
  });
}
