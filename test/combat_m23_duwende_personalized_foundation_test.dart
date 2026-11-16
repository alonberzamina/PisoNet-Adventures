import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_snapshot_codec.dart';
import 'package:pisonet_adventures/features/dula/domain/personalized_combat_foundation.dart';

void main() {
  test('Duwende exposes the locked three-action personalized contract', () {
    final profile = combatProfileFor('duwende');
    expect(profile.maxHp, 105);
    expect(profile.move, 1);
    expect(profile.attacks, hasLength(3));

    final pitik = profile.attacks[0];
    expect(pitik.id, 'duwende_stone_toss');
    expect(pitik.name, 'Pitik-Bato');
    expect(pitik.damage, 16);
    expect(pitik.playerReach, isFalse);

    final punso = profile.attacks[1];
    expect(punso.id, 'duwende_earth_ripple');
    expect(punso.name, 'Punso');
    expect(punso.damage, 0);

    final tabi = profile.attacks[2];
    expect(tabi.id, 'duwende_tabi_tabi_po');
    expect(tabi.name, 'Tabi-Tabi Po');
    expect(tabi.damage, 0);
    expect(tabi.playerReach, isFalse);
  });

  test('Duwende status identifiers and two-round cooldowns are stable', () {
    expect(
      PersonalizedCombatStatusKind.values,
      containsAll(<PersonalizedCombatStatusKind>[
        PersonalizedCombatStatusKind.punsoMoveDenied,
        PersonalizedCombatStatusKind.tabiTabiShield,
      ]),
    );
    final match = DulaMatchController()..round = 4;
    match.punsoLastUsedRoundByBeing['duwende-a'] = 4;
    match.tabiTabiLastUsedRoundByBeing['duwende-a'] = 4;
    expect(match.isPunsoOnCooldown('duwende-a'), isTrue);
    expect(match.isTabiTabiOnCooldown('duwende-a'), isTrue);
    match.round = 6;
    expect(match.isPunsoOnCooldown('duwende-a'), isFalse);
    expect(match.isTabiTabiOnCooldown('duwende-a'), isFalse);
  });

  test('Duwende cooldown and shield foundation survives synchronization', () {
    final match = DulaMatchController();
    match.punsoLastUsedRoundByBeing['duwende-a'] = 3;
    match.tabiTabiLastUsedRoundByBeing['duwende-a'] = 4;
    match.tabiTabiShieldByBeing['ally-a'] = 8;

    final restored = DulaMatchSnapshotCodec.decode(
      DulaMatchSnapshotCodec.encode(match),
    );
    expect(restored.punsoLastUsedRoundByBeing['duwende-a'], 3);
    expect(restored.tabiTabiLastUsedRoundByBeing['duwende-a'], 4);
    expect(restored.tabiTabiShieldFor('ally-a'), 8);
  });
}
