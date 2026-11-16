import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_adventure_map_catalog.dart';

void main() {
  test('M19 Book 1 catalog uses the three validated Court artwork assets', () {
    expect(
      SuroyBook1AdventureMapCatalog.siquijor.assetPath,
      'assets/courts/approved_siquijor_map_v2.png',
    );
    expect(
      SuroyBook1AdventureMapCatalog.davao.assetPath,
      'assets/courts/davao_region_court_16.png',
    );
    expect(
      SuroyBook1AdventureMapCatalog.biringan.assetPath,
      'assets/courts/biringan_court_17.png',
    );
  });

  test('M19 initial access profile limits hex entry without locking the map', () {
    final profile =
        SuroyBook1AdventureMapCatalog.siquijor.initialProfile();
    expect(profile.accessibleHexes.length, lessThan(30));
    expect(profile.accessibleHexes, contains(0));
  });
}
