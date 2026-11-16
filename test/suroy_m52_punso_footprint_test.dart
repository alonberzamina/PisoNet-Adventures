import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_duwende_skill_runtime.dart';

void main() {
  test('M52 Punso is target hex plus up to two directional adjacent hexes', () {
    final footprint = const SuroyDuwendeSkillRuntime().punsoAffectedHexes(
      originHex: 10,
      targetHex: 11,
      accessibleHexes: <int>[for (var i = 0; i < 30; i++) i],
    );

    expect(footprint, contains(11));
    expect(footprint.length, lessThanOrEqualTo(3));
    expect(footprint, isNot(contains(10)));
  });
}
