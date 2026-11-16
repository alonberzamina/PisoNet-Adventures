import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_endgame_kapre_healing.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';

SuroyPlayerBeing _being({
  required String id,
  required SuroyPlayerBeingKind kind,
  required int hex,
  required int maxHp,
  required int hp,
}) =>
    SuroyPlayerBeing(
      runtimeId: id,
      kind: kind,
      hex: hex,
      maxHp: maxHp,
      hp: hp,
      attackDamage: 10,
      attackRange: 1,
    );

void main() {
  test('M76.22.2 Story Kapre and adjacent controlled Beings heal +30 at new round', () {
    final party = SuroyPlayerPartyState(
      beings: <String, SuroyPlayerBeing>{
        'kapre': _being(
          id: 'kapre',
          kind: SuroyPlayerBeingKind.kapre,
          hex: 15,
          maxHp: 80,
          hp: 60,
        ),
        'aswang': _being(
          id: 'aswang',
          kind: SuroyPlayerBeingKind.aswang,
          hex: 14,
          maxHp: 50,
          hp: 30,
        ),
        'duwende': _being(
          id: 'duwende',
          kind: SuroyPlayerBeingKind.duwende,
          hex: 17,
          maxHp: 30,
          hp: 28,
        ),
        'tikbalang': _being(
          id: 'tikbalang',
          kind: SuroyPlayerBeingKind.tikbalang,
          hex: 0,
          maxHp: 60,
          hp: 40,
        ),
      },
    );

    final result = const SuroyBook1EndgameKapreHealingRuntime().applyNewRound(
      partyState: party,
    );

    expect(result.partyState.beings['kapre']!.hp, 80);
    expect(result.partyState.beings['aswang']!.hp, 50);
    expect(result.partyState.beings['duwende']!.hp, 30);
    expect(result.partyState.beings['tikbalang']!.hp, 40);
    expect(result.healingByBeingId, <String, int>{
      'aswang': 20,
      'duwende': 2,
      'kapre': 20,
    });
  });

  test('M76.22 moving Kapre moves the healing footprint', () {
    final original = SuroyPlayerPartyState(
      beings: <String, SuroyPlayerBeing>{
        'kapre': _being(
          id: 'kapre',
          kind: SuroyPlayerBeingKind.kapre,
          hex: 15,
          maxHp: 80,
          hp: 60,
        ),
        'old_neighbor': _being(
          id: 'old_neighbor',
          kind: SuroyPlayerBeingKind.aswang,
          hex: 20,
          maxHp: 50,
          hp: 20,
        ),
        'new_neighbor': _being(
          id: 'new_neighbor',
          kind: SuroyPlayerBeingKind.duwende,
          hex: 8,
          maxHp: 30,
          hp: 10,
        ),
      },
    );
    final moved = const SuroyPlayerPartyRuntime().move(
      state: original,
      runtimeId: 'kapre',
      destinationHex: 9,
    );

    final result = const SuroyBook1EndgameKapreHealingRuntime().applyNewRound(
      partyState: moved,
    );

    expect(result.partyState.beings['kapre']!.hp, 80);
    expect(result.partyState.beings['old_neighbor']!.hp, 20);
    expect(result.partyState.beings['new_neighbor']!.hp, 30);
    expect(result.healingByBeingId.containsKey('old_neighbor'), isFalse);
    expect(result.healingByBeingId['new_neighbor'], 20);
  });

  test('M76.22 defeated allied Being is not revived by Kapre aura', () {
    final defeated = _being(
      id: 'defeated',
      kind: SuroyPlayerBeingKind.aswang,
      hex: 14,
      maxHp: 50,
      hp: 0,
    ).copyWith(status: SuroyPlayerBeingStatus.defeated);
    final party = SuroyPlayerPartyState(
      beings: <String, SuroyPlayerBeing>{
        'kapre': _being(
          id: 'kapre',
          kind: SuroyPlayerBeingKind.kapre,
          hex: 15,
          maxHp: 80,
          hp: 80,
        ),
        'defeated': defeated,
      },
    );

    final result = const SuroyBook1EndgameKapreHealingRuntime().applyNewRound(
      partyState: party,
    );

    expect(result.partyState.beings['defeated']!.hp, 0);
    expect(result.healingByBeingId, isEmpty);
  });

  test('M76.22 adventure wiring uses mobile aura only for endgame combat', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(
      source,
      contains(
        '''_isEndgameCombat
        ? const SuroyBook1EndgameKapreHealingRuntime().applyNewRound(''',
      ),
    );
    expect(
      RegExp(
        r'SuroyBook1EndgameKapreHealingRuntime\(\)\.applyNewRound\(',
      ).allMatches(source).length,
      2,
    );
    expect(
      source,
      isNot(contains(
        'SuroyBook1EndgameKapreHealingRuntime().applyNewRound(\n'
        '            partyState: nextParty,\n'
        '            healPerRound: _activeCombatModifiers.nakaugatHealPerRound,'
      )),
    );
    expect(SuroyBook1EndgameKapreHealingRuntime.healPerNewRound, 30);
    expect(
      RegExp(r'const SuroyKapreNakaugat\(\)\.applyNewRound\(')
          .allMatches(source)
          .length,
      2,
    );
    expect(
      source,
      contains('_affinityHealPulseByBeingId'),
    );
    expect(
      source,
      contains('receivedHealing:'),
    );

    final courtSource = File(
      'lib/features/suroy/pixel_parity/presentation/dula_court_presentation_parity.dart',
    ).readAsStringSync();
    expect(courtSource, contains('_externalHealingByInstance'));
    expect(courtSource, contains('floatingHealByInstance: _externalHealingByInstance'));
  });
}
