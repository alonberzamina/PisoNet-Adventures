import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/court16_davao_hex_matrix.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

void main() {
  test('Court 16 uses the approved dedicated background asset', () {
    final court = BibayCourtManifest.davaoRegionCourt16;
    expect(court.id, Court16DavaoHexMatrix.courtId);
    expect(court.usesHexEngagement, isTrue);
    expect(court.mapAsset, 'assets/courts/davao_region_court_16.png');

    final asset = File('assets/courts/davao_region_court_16.png');
    expect(asset.existsSync(), isTrue);
    expect(asset.lengthSync(), greaterThan(100000));
  });

  test('Court 16 follows Court 15 map-asset plus exact-hex overlay architecture', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(source, contains('if(courtDefinition.mapAsset!=null)'));
    expect(source, contains('_PerspectiveHexMesh.artwork'));
    expect(source, contains('painter:_HexStateGlowPainter('));
    expect(source, contains('required this.courtDefinition'));
    expect(source, contains('CourtExactHexTerrainResolver.baseAffinitiesAt('));

    expect(source, isNot(contains('_Court16DavaoScatteredZonePainter')));
    expect(source, isNot(contains("ValueKey('court16-davao-scattered-biomes')")));
    expect(source, isNot(contains('_Court16DavaoContinuousLandscapePainter')));
  });

  test('Court 15 approved map remains unchanged', () {
    expect(
      BibayCourtManifest.siquijorHexCourt15.mapAsset,
      'assets/courts/approved_siquijor_map_v2.png',
    );
  });
}
