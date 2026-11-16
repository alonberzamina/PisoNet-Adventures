import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_canonical_skill_registry.dart';

void main() {
  test('M41 future skill milestones can resolve identities by stable ID', () {
    expect(
      SuroyCanonicalSkillRegistry.findById('tikbalang_branch_throw')?.name,
      'Hagis-Sanga',
    );
    expect(
      SuroyCanonicalSkillRegistry.findById('duwende_tabi_tabi_po')?.name,
      'Tabi-Tabi Po',
    );
    expect(
      SuroyCanonicalSkillRegistry.findById('aswang_balat_kayo')?.name,
      'Balat-Kayo',
    );
    expect(SuroyCanonicalSkillRegistry.findById('not_a_skill'), isNull);
  });
}
