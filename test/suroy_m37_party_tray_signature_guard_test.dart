import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/data/suroy_player_party_snapshot.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';

void main() {
  test('M37 persisted party carries the tray signature used to create it', () {
    const snapshot = SuroyPlayerPartySnapshot(
      mapId: 'biringan',
      traySignature: 'being:kapre=1',
      party: SuroyPlayerPartyState(),
    );

    final restored = SuroyPlayerPartySnapshot.fromJson(snapshot.toJson());

    expect(restored!.traySignature, 'being:kapre=1');
    expect(restored.traySignature == 'being:aswang=1', isFalse);
  });
}
