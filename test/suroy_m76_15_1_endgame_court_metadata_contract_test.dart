import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_endgame_court_catalog.dart';

void main() {
  test('M76.15.1 Suroy endgame court owns location metadata', () {
    final court = SuroyEndgameCourtCatalog.siquijor;

    expect(court.id, 'siquijor_hex_15');
    expect(court.location, 'Siquijor');
    expect(court.mapId, 'siquijor');
    expect(court.mapAsset, 'assets/courts/approved_siquijor_map_v2.png');
  });
}
