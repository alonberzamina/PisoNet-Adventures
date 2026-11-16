import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pisonet_adventures/features/suroy/pve/data/suroy_player_party_repository.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('M37 persists party state independently per Story map', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    const repository = SuroyPlayerPartyRepository();

    const party = SuroyPlayerPartyState(
      beings: <String, SuroyPlayerBeing>{
        'player_duwende_1': SuroyPlayerBeing(
          runtimeId: 'player_duwende_1',
          kind: SuroyPlayerBeingKind.duwende,
          hex: 4,
          maxHp: 30,
          hp: 10,
          attackDamage: 10,
          attackRange: 1,
        ),
      },
      nextOrdinal: 2,
    );

    expect(
      await repository.saveForMap(
        mapId: 'davao',
        traySignature: 'being:duwende=1',
        party: party,
      ),
      isTrue,
    );

    final restored = await repository.loadForMap('davao');
    expect(restored, isNotNull);
    expect(restored!.party.beings['player_duwende_1']!.hp, 10);
    expect(await repository.loadForMap('siquijor'), isNull);
  });
}
