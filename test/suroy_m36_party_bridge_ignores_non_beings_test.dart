import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/tray/domain/suroy_tray_party_bridge.dart';
import 'package:pisonet_adventures/features/suroy/tray/domain/suroy_tray_snapshot.dart';

void main() {
  test('M36 party bridge ignores non-Being and unsupported Coin entries', () {
    const tray = SuroyTraySnapshot(
      coinQuantities: <String, int>{
        'being:aswang': 1,
        'trap:snare_wire': 2,
        'power:ipo_ipo': 1,
        'being:future_unknown': 1,
      },
    );

    final party = const SuroyTrayPartyBridge().buildParty(
      tray: tray,
      startHex: 5,
    );

    expect(party.activeBeings, hasLength(1));
  });
}
