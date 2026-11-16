import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_endgame_court_bridge.dart';

void main() {
  test('M8 maps abstract endgame Court to Court15 exact-hex template', () {
    const bridge = SuroyEndgameCourtBridge();
    final court = bridge.resolveCourt(SuroyEndgameCourtIds.prototypeDomainCourtId);

    expect(court.id, SuroyEndgameCourtIds.prototypeTemplateCourtId);
    expect(court.usesHexEngagement, isTrue);
    expect(court.mapAsset, 'assets/courts/approved_siquijor_map_v2.png');
    expect(court.playableHexCount, 30);
  });
}
