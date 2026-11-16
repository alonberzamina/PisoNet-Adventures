import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_court_entry_side.dart';

void main() {
  test('M65 mirrors 3x10 geometry between opposite entry edges', () {
    expect(SuroyCourtEntryPlacement.mirrorHex3x10(0), 27);
    expect(SuroyCourtEntryPlacement.mirrorHex3x10(1), 28);
    expect(SuroyCourtEntryPlacement.mirrorHex3x10(2), 29);
    expect(SuroyCourtEntryPlacement.mirrorHex3x10(27), 0);
    expect(SuroyCourtEntryPlacement.mirrorHex3x10(14), 17);
  });
}
