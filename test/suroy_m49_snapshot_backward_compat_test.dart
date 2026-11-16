import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/data/suroy_player_party_snapshot.dart';

void main() {
  test('M49 old Manananggal save upgrades to co-located split body', () {
    final decoded = SuroyPlayerPartySnapshot.fromJson(<String, Object>{
      'version': 1,
      'mapId': 'siquijor',
      'traySignature': 'sig',
      'nextOrdinal': 2,
      'beings': <Object>[
        <String, Object>{
          'runtimeId': 'player_manananggal_1',
          'kind': 'manananggal',
          'hex': 10,
          'maxHp': 45,
          'hp': 45,
          'attackDamage': 20,
          'attackRange': 1,
          'status': 'active',
        },
      ],
    });

    expect(decoded, isNotNull);
    final being = decoded!.party.beings['player_manananggal_1']!;
    expect(being.secondaryHex, 10);
    expect(being.hasSplitBody, isTrue);
  });
}
