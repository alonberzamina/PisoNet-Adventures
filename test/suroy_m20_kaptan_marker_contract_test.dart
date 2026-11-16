import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_adventure_markers.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_hex_access.dart';

void main() {
  test('M20 KAPTAN marker requires the exact Book 1 endgame gate', () {
    final marker = SuroyBook1MarkerCatalog.markers
        .singleWhere((marker) => marker.id == 'siquijor_kaptan_gate');

    expect(
      marker.requiredStoryFlags,
      contains(SuroyBook1StoryGates.kaptanEndgame),
    );
    expect(marker.hex, 19);
  });
}
