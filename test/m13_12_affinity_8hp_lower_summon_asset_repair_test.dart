
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M13.12-R3 Lower Body never requests nonexistent summon atlas frames', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    final start = source.indexOf('final manananggalLowerFrameName=');
    final end = source.indexOf('final manananggalLowerFrameAsset=', start);
    expect(start, greaterThanOrEqualTo(0));
    expect(end, greaterThan(start));

    final lower = source.substring(start, end);

    expect(
      lower,
      contains("ManananggalAnimationState.summon=>'idle_1'"),
    );
    expect(
      lower,
      isNot(contains('manananggalSummonPoseName(manananggalProgress)')),
    );

    expect(
      File(
        'assets/beings/manananggal_production_atlas/'
        'manananggal_lower_idle_1.png',
      ).existsSync(),
      isTrue,
    );
  });

  test('M13.12-R3 Upper Body still uses approved summon pose sequence', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    final start = source.indexOf('final manananggalUpperFrameName=');
    final end = source.indexOf('final manananggalUpperFrameAsset=', start);
    expect(start, greaterThanOrEqualTo(0));
    expect(end, greaterThan(start));

    expect(
      source.substring(start, end),
      contains('manananggalSummonPoseName(manananggalProgress)'),
    );
  });

  test('M13.12-R3 affinity policy uses approved 8 HP caps', () {
    final policy = File(
      'lib/features/dula/domain/affinity_effect_type.dart',
    ).readAsStringSync();

    expect(policy, contains('if(type==AffinityEffectType.type1)return 8'));
    expect(policy, contains('8*matched/zoneAffinities.length'));

    expect(
      policy,
      isNot(contains('if(type==AffinityEffectType.type1)return 30')),
    );
    expect(policy, isNot(contains('15*matched/zoneAffinities.length')));
  });

  test('M13.12-R3 Manananggal shared healing still uses affinity policy', () {
    final controller = File(
      'lib/features/dula/domain/dula_match_controller.dart',
    ).readAsStringSync();

    final start = controller.indexOf('void _applyZoneAffinityHealing()');
    expect(start, greaterThanOrEqualTo(0));

    final section = controller.substring(start);

    expect(section, contains('AffinityHealingPolicy.potential('));
    expect(
      section,
      contains('(split.maxHp - split.sharedHp).clamp(0, potential)'),
    );
  });
}
