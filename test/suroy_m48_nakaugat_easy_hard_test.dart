import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_encounter_difficulty.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_nakaugat.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';

void main() {
  test('M48 Easy gives stronger Nakaugat healing than Hard', () {
    const kapre = SuroyPlayerBeing(
      runtimeId: 'kapre',
      kind: SuroyPlayerBeingKind.kapre,
      hex: 5,
      maxHp: 80,
      hp: 50,
      attackDamage: 32,
      attackRange: 1,
    );
    const party = SuroyPlayerPartyState(
      beings: <String, SuroyPlayerBeing>{'kapre': kapre},
    );

    final easy = const SuroyKapreNakaugat().applyNewRound(
      partyState: party,
      mapId: 'siquijor',
      healPerRound:
          SuroyEncounterDifficultyCatalog.easy.nakaugatHealPerRound,
    );
    final hard = const SuroyKapreNakaugat().applyNewRound(
      partyState: party,
      mapId: 'siquijor',
      healPerRound:
          SuroyEncounterDifficultyCatalog.hard.nakaugatHealPerRound,
    );

    expect(easy.partyState.beings['kapre']!.hp, 62);
    expect(hard.partyState.beings['kapre']!.hp, 54);
    expect(easy.totalHealing, 12);
    expect(hard.totalHealing, 4);
  });
}
