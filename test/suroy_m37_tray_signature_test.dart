import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/tray/domain/suroy_tray_snapshot.dart';

void main() {
  test('M37 tray signature is stable regardless of Map insertion order', () {
    const first = SuroyTraySnapshot(
      coinQuantities: <String, int>{
        'being:tiyanak': 2,
        'being:aswang': 1,
      },
    );
    const second = SuroyTraySnapshot(
      coinQuantities: <String, int>{
        'being:aswang': 1,
        'being:tiyanak': 2,
      },
    );

    expect(first.signature, second.signature);
    expect(first.signature, 'being:aswang=1|being:tiyanak=2');
  });
}
