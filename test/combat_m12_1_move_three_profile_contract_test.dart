import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';

void main() {
  test('Manananggal is the approved Move +3 profile', () {
    expect(combatProfileFor('manananggal').move, 3);
    for (final profile in prototypeCombatProfiles) {
      expect(profile.move, inInclusiveRange(1, 3));
    }
  });
}
