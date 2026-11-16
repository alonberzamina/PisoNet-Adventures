import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/tray/domain/suroy_tray_party_bridge.dart';
import 'package:pisonet_adventures/features/suroy/tray/domain/suroy_tray_snapshot.dart';

void main() {
  test('M36 real Suroy roster supports Manananggal', () {
    const tray = SuroyTraySnapshot(
      coinQuantities: <String, int>{'being:manananggal': 1},
    );

    final party = const SuroyTrayPartyBridge().buildParty(
      tray: tray,
      startHex: 8,
    );

    final being = party.activeBeings.single;
    expect(being.kind, SuroyPlayerBeingKind.manananggal);
    expect(
      SuroyPlayerBeingStatsCatalog.forKind(
        SuroyPlayerBeingKind.manananggal,
      ).maxHp,
      greaterThan(0),
    );
  });
}
