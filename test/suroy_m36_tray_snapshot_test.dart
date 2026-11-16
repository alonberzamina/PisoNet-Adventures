import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/tray/domain/suroy_tray_snapshot.dart';

void main() {
  test('M36 Suroy tray snapshot counts independent Coin quantities', () {
    const tray = SuroyTraySnapshot(
      coinQuantities: <String, int>{
        'being:aswang': 2,
        'being:duwende': 1,
        'power:sample': 1,
      },
    );

    expect(tray.totalCount, 4);
    expect(tray.quantityFor('being:aswang'), 2);
    expect(tray.beingEntries, hasLength(2));
    expect(tray.isWithinCapacity, isTrue);
  });
}
