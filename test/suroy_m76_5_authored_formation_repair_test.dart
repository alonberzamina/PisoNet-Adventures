import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_authored_party.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_davao_profile.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';

void main() {
  test('M76.5 materializes the four authored Davao allies on live party state', () {
    final party = const SuroyBook1EndgameAuthoredParty()
        .ensureDavaoOpening(const SuroyPlayerPartyState());

    expect(party.activeBeings.length, 4);

    int hexOf(SuroyPlayerBeingKind kind) =>
        party.activeBeings.singleWhere((being) => being.kind == kind).hex;

    expect(
      hexOf(SuroyPlayerBeingKind.aswang),
      SuroyBook1EndgameDavaoProfile.aswangStartHex,
    );
    expect(
      hexOf(SuroyPlayerBeingKind.kapre),
      SuroyBook1EndgameDavaoProfile.kapreAnchorHex,
    );
    expect(
      hexOf(SuroyPlayerBeingKind.duwende),
      SuroyBook1EndgameDavaoProfile.duwendeStartHex,
    );
    expect(
      hexOf(SuroyPlayerBeingKind.tikbalang),
      SuroyBook1EndgameDavaoProfile.tikbalangStartHex,
    );
  });

  test('M76.5 preserves existing canonical runtime identity and HP', () {
    const existing = SuroyPlayerBeing(
      runtimeId: 'story_aswang',
      kind: SuroyPlayerBeingKind.aswang,
      hex: 0,
      maxHp: 50,
      hp: 23,
      attackDamage: 36,
      attackRange: 1,
    );
    const initial = SuroyPlayerPartyState(
      beings: <String, SuroyPlayerBeing>{'story_aswang': existing},
      nextOrdinal: 8,
    );

    final repaired =
        const SuroyBook1EndgameAuthoredParty().ensureDavaoOpening(initial);
    final aswang = repaired.beings['story_aswang']!;

    expect(aswang.hp, 23);
    expect(aswang.runtimeId, 'story_aswang');
    expect(aswang.hex, SuroyBook1EndgameDavaoProfile.aswangStartHex);
    expect(repaired.nextOrdinal, 11);
  });
}
