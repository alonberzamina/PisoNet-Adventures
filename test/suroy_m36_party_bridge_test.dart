import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/tray/domain/suroy_tray_party_bridge.dart';
import 'package:pisonet_adventures/features/suroy/tray/domain/suroy_tray_snapshot.dart';

void main() {
  test('M36 persisted Suroy Being Coins create the allied party', () {
    const tray = SuroyTraySnapshot(
      coinQuantities: <String, int>{
        'being:aswang': 1,
        'being:tiyanak': 2,
      },
    );

    final party = const SuroyTrayPartyBridge().buildParty(
      tray: tray,
      startHex: 12,
    );

    expect(party.activeBeings, hasLength(3));
    expect(
      party.activeBeings.where((being) => being.kind == SuroyPlayerBeingKind.aswang),
      hasLength(1),
    );
    expect(
      party.activeBeings.where((being) => being.kind == SuroyPlayerBeingKind.tiyanak),
      hasLength(2),
    );
    expect(party.activeBeings.every((being) => being.hex == 12), isTrue);
  });
}
