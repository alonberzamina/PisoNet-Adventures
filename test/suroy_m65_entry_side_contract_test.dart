import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_court_entry_side.dart';

void main() {
  test('M65 maps the two established Court edges to exact entry hexes', () {
    expect(SuroyCourtEntryPlacement.maya.startHex, 28);
    expect(SuroyCourtEntryPlacement.maya.entryEdgeHexes, <int>{27, 28, 29});
    expect(SuroyCourtEntryPlacement.diego.startHex, 1);
    expect(SuroyCourtEntryPlacement.diego.entryEdgeHexes, <int>{0, 1, 2});
  });
}
