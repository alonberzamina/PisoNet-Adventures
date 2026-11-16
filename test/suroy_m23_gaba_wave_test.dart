import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_bakunawa_final_battle.dart';

void main() {
  test('M23 uses GABA versions of familiar playable Beings in authored waves', () {
    const rules = SuroyBakunawaBattleRules();

    final ids = <String>{
      for (final wave in rules.waves)
        for (final unit in wave.units) unit.playableBeingId,
    };

    expect(ids, contains('duwende'));
    expect(ids, contains('aswang'));
    expect(ids, contains('tiyanak'));
    expect(ids, contains('tikbalang'));
    expect(rules.waves.length, 3);
  });
}
