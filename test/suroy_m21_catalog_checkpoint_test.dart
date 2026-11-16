import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_adventure_markers.dart';

void main() {
  test('M21 Book 1 catalog includes an Adventure checkpoint marker', () {
    final checkpoint = SuroyBook1MarkerCatalog.markers.singleWhere(
      (marker) => marker.kind == SuroyAdventureMarkerKind.checkpoint,
    );

    expect(checkpoint.checkpointId, isNotNull);
    expect(checkpoint.mapId, 'siquijor');
  });

  test('M21 Davao GABA marker has a concrete encounter id', () {
    final marker = SuroyBook1MarkerCatalog.markers.singleWhere(
      (marker) => marker.id == 'davao_gaba_encounter',
    );
    expect(marker.encounterId, 'davao_gaba_encounter');
  });
}
