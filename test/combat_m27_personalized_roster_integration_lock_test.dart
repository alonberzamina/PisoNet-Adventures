import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/being_attack.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_snapshot_codec.dart';

void main() {
  test('finalized personalized roster identities and numbers stay locked', () {
    const expected = <String, List<(String, String, int, AttackRange, AreaPattern)>>{
      'aswang': <(String, String, int, AttackRange, AreaPattern)>[
        ('aswang_claw', 'Kalmot', 36, AttackRange.melee, AreaPattern.single),
        ('aswang_pounce', 'Tik-tik', 27, AttackRange.range1, AreaPattern.single),
        ('aswang_balat_kayo', 'Balat-Kayo', 0, AttackRange.melee, AreaPattern.zone),
      ],
      'tikbalang': <(String, String, int, AttackRange, AreaPattern)>[
        ('tikbalang_wild_kick', 'Sipa', 28, AttackRange.melee, AreaPattern.single),
        ('tikbalang_lost_trail', 'Ikot-Ikot', 0, AttackRange.range1, AreaPattern.zone),
        ('tikbalang_branch_throw', 'Hagis-Sanga', 20, AttackRange.range2, AreaPattern.single),
      ],
      'kapre': <(String, String, int, AttackRange, AreaPattern)>[
        ('kapre_heavy_strike', 'Hampas', 32, AttackRange.melee, AreaPattern.zone),
        ('kapre_smoke_burst', 'Usok', 0, AttackRange.range2, AreaPattern.zone),
      ],
      'manananggal': <(String, String, int, AttackRange, AreaPattern)>[
        ('manananggal_talon_slash', 'Dagit', 31, AttackRange.melee, AreaPattern.single),
        ('manananggal_viscera_lash', 'Hagupit', 25, AttackRange.range1, AreaPattern.single),
        ('manananggal_pagaspas', 'Pagaspas', 0, AttackRange.melee, AreaPattern.zone),
      ],
      'duwende': <(String, String, int, AttackRange, AreaPattern)>[
        ('duwende_stone_toss', 'Pitik-Bato', 16, AttackRange.range1, AreaPattern.single),
        ('duwende_earth_ripple', 'Punso', 0, AttackRange.range1, AreaPattern.zone),
        ('duwende_tabi_tabi_po', 'Tabi-Tabi Po', 0, AttackRange.melee, AreaPattern.zone),
      ],
      'sirena': <(String, String, int, AttackRange, AreaPattern)>[
        ('sirena_claw', 'Buntot-Hampas', 28, AttackRange.melee, AreaPattern.single),
        ('sirena_water_lash', 'Flash Flood', 0, AttackRange.range1, AreaPattern.zone),
        ('sirena_luring_song', 'Luring Song', 0, AttackRange.range2, AreaPattern.single),
      ],
      'tiyanak': <(String, String, int, AttackRange, AreaPattern)>[
        ('tiyanak_kagat', 'Kagat', 10, AttackRange.melee, AreaPattern.single),
        ('tiyanak_tae_throw', 'Tae Throw', 0, AttackRange.range1, AreaPattern.single),
        ('tiyanak_cry', 'Bakho', 0, AttackRange.melee, AreaPattern.zone),
      ],
    };

    for (final entry in expected.entries) {
      final attacks = combatProfileFor(entry.key).attacks;
      expect(attacks, hasLength(entry.value.length), reason: entry.key);
      for (var index = 0; index < attacks.length; index++) {
        final actual = attacks[index];
        final locked = entry.value[index];
        expect(
          (actual.id, actual.name, actual.damage, actual.range, actual.area),
          locked,
          reason: '${entry.key} attack $index',
        );
      }
    }
  });

  test('every reusable personalized skill follows R, blocked R+1, ready R+2', () {
    final match = DulaMatchController()..round = 4;
    match.luringSongLastUsedRoundByBeing['sirena'] = 4;
    match.ikotIkotLastUsedRoundByBeing['tikbalang'] = 4;
    match.pagaspasLastUsedRoundByBeing['manananggal'] = 4;
    match.punsoLastUsedRoundByBeing['duwende-punso'] = 4;
    match.tabiTabiLastUsedRoundByBeing['duwende-tabi'] = 4;
    match.balatKayoLastUsedRoundByBeing['aswang'] = 4;

    bool allBlocked() =>
        match.isLuringSongOnCooldown('sirena') &&
        match.isIkotIkotOnCooldown('tikbalang') &&
        match.isPagaspasOnCooldown('manananggal') &&
        match.isPunsoOnCooldown('duwende-punso') &&
        match.isTabiTabiOnCooldown('duwende-tabi') &&
        match.isBalatKayoOnCooldown('aswang');

    expect(allBlocked(), isTrue);
    match.round = 5;
    expect(allBlocked(), isTrue);
    match.round = 6;
    expect(allBlocked(), isFalse);
  });

  test('all personalized cooldown and shield authority survives sync', () {
    final match = DulaMatchController();
    match.luringSongLastUsedRoundByBeing['sirena'] = 2;
    match.ikotIkotLastUsedRoundByBeing['tikbalang'] = 3;
    match.pagaspasLastUsedRoundByBeing['manananggal'] = 4;
    match.punsoLastUsedRoundByBeing['duwende-punso'] = 5;
    match.tabiTabiLastUsedRoundByBeing['duwende-tabi'] = 6;
    match.balatKayoLastUsedRoundByBeing['aswang'] = 7;
    match.tabiTabiShieldByBeing['ally'] = 8;

    final restored = DulaMatchSnapshotCodec.decode(
      DulaMatchSnapshotCodec.encode(match),
    );
    expect(restored.luringSongLastUsedRoundByBeing['sirena'], 2);
    expect(restored.ikotIkotLastUsedRoundByBeing['tikbalang'], 3);
    expect(restored.pagaspasLastUsedRoundByBeing['manananggal'], 4);
    expect(restored.punsoLastUsedRoundByBeing['duwende-punso'], 5);
    expect(restored.tabiTabiLastUsedRoundByBeing['duwende-tabi'], 6);
    expect(restored.balatKayoLastUsedRoundByBeing['aswang'], 7);
    expect(restored.tabiTabiShieldFor('ally'), 8);
  });
}
