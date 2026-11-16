import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_hex_rules.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_siege_contract.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_combatant.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_pagaspas_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_hex_affinity_registry.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';

SuroyPlayerBeing being(
  String id,
  SuroyPlayerBeingKind kind,
  int hex, {
  int? secondaryHex,
}) {
  return SuroyPlayerBeing(
    runtimeId: id,
    kind: kind,
    hex: hex,
    secondaryHex: secondaryHex,
    maxHp: 100,
    hp: 100,
    attackDamage: 20,
    attackRange: 1,
  );
}

(int, int) pushGeometry(int bossHex) {
  final adjacent = SuroyHexRules.adjacentHexes(bossHex).toList()..sort();
  for (final affected in adjacent) {
    final d = SuroyHexRules.distance(bossHex, affected);
    final candidates = SuroyHexRules.adjacentHexes(affected).toList()..sort();
    for (final candidate in candidates) {
      if (SuroyHexRules.distance(bossHex, candidate) == d + 1) {
        return (affected, candidate);
      }
    }
  }
  throw StateError('No outward geometry');
}

void main() {
  const runtime = SuroyBook1BossPagaspasRuntime();
  const boss = SuroyBook1BossCombatant(
    runtimeId: 'book1_boss_manananggal',
    boss: SuroyBook1EndgameBoss.manananggal,
    hex: 28,
    maxHp: 70,
    hp: 70,
  );

  test('M77.36D exact self+adjacent footprint pushes one hex outward, 0 damage', () {
    final g = pushGeometry(boss.hex);
    final ally = being('ally', SuroyPlayerBeingKind.aswang, g.$1);
    final result = runtime.resolve(
      boss: boss,
      partyState: SuroyPlayerPartyState(
        beings: <String, SuroyPlayerBeing>{'ally': ally},
      ),
      skillState: const SuroyBook1BossSkillState(),
      round: 2,
      mapId: 'biringan',
      accessibleHexes: List<int>.generate(SuroyHexRules.hexCount, (i) => i),
      hostileOccupiedHexes: <int>{boss.hex},
    );

    expect(result.applied, isTrue);
    expect(
      result.affectedHexes,
      <int>{boss.hex, ...SuroyHexRules.adjacentHexes(boss.hex)},
    );
    final moved = result.partyState.beings['ally']!;
    expect(moved.hp, ally.hp);
    expect(SuroyHexRules.distance(boss.hex, moved.hex),
        SuroyHexRules.distance(boss.hex, ally.hex) + 1);
  });

  test('M77.36D cooldown is unavailable R+1 and ready R+2', () {
    const state = SuroyBook1BossSkillState();
    final used = state.usePagaspas(runtimeId: boss.runtimeId, round: 4);
    expect(used.isPagaspasOnCooldown(boss.runtimeId, 5), isTrue);
    expect(used.isPagaspasOnCooldown(boss.runtimeId, 6), isFalse);
    expect(used.pagaspasReadyRound(boss.runtimeId), 6);
  });

  test('M77.36D split Being preserves shared identity/HP and moves one affected body', () {
    final g = pushGeometry(boss.hex);
    final footprint = <int>{boss.hex, ...SuroyHexRules.adjacentHexes(boss.hex)};
    final upper = List<int>.generate(SuroyHexRules.hexCount, (i) => i)
        .firstWhere((hex) => !footprint.contains(hex) && hex != g.$2);
    final split = being(
      'split',
      SuroyPlayerBeingKind.manananggal,
      upper,
      secondaryHex: g.$1,
    );
    final result = runtime.resolve(
      boss: boss,
      partyState: SuroyPlayerPartyState(
        beings: <String, SuroyPlayerBeing>{'split': split},
      ),
      skillState: const SuroyBook1BossSkillState(),
      round: 2,
      mapId: 'biringan',
      accessibleHexes: List<int>.generate(SuroyHexRules.hexCount, (i) => i),
      hostileOccupiedHexes: <int>{boss.hex},
    );
    final moved = result.partyState.beings['split']!;
    expect(result.pushedBeingIds, <String>{'split'});
    expect(moved.runtimeId, split.runtimeId);
    expect(moved.hp, split.hp);
    expect(moved.hex, upper);
    expect(moved.secondaryHex, isNot(g.$1));
  });

  test('M77.36D Nakaugat Kapre is immune to forced movement', () {
    int? forestHex;
    for (var hex = 0; hex < SuroyHexRules.hexCount; hex++) {
      if (SuroyBook1HexAffinityRegistry.hasForest(
        mapId: 'siquijor',
        hex: hex,
      )) {
        forestHex = hex;
        break;
      }
    }
    expect(forestHex, isNotNull);
    final adjacent = SuroyHexRules.adjacentHexes(forestHex!).toList()..sort();
    expect(adjacent, isNotEmpty);
    final localBoss = SuroyBook1BossCombatant(
      runtimeId: boss.runtimeId,
      boss: boss.boss,
      hex: adjacent.first,
      maxHp: boss.maxHp,
      hp: boss.hp,
    );
    final kapre = being('kapre', SuroyPlayerBeingKind.kapre, forestHex);
    final result = runtime.resolve(
      boss: localBoss,
      partyState: SuroyPlayerPartyState(
        beings: <String, SuroyPlayerBeing>{'kapre': kapre},
      ),
      skillState: const SuroyBook1BossSkillState(),
      round: 2,
      mapId: 'siquijor',
      accessibleHexes: List<int>.generate(SuroyHexRules.hexCount, (i) => i),
      hostileOccupiedHexes: <int>{localBoss.hex},
    );
    expect(result.applied, isTrue);
    expect(result.blockedBeingIds, contains('kapre'));
    expect(result.partyState.beings['kapre']!.hex, forestHex);
    expect(result.partyState.beings['kapre']!.hp, kapre.hp);
  });

  test('M77.36D Story dispatch stays outside generic GABA Manananggal', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final engine = File(
      'lib/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart',
    ).readAsStringSync();

    expect(screen, contains('SuroyBook1BossPagaspasRuntime().resolve'));
    expect(screen, contains("'manananggal_pagaspas'"));
    expect(screen, contains('_gabaAttackPulseById[boss.runtimeId]'));
    expect(engine, isNot(contains('SuroyGabaBeingKind.manananggal')));
  });
}
