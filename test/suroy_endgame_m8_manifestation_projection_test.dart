import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_endgame_prototype.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_endgame_court_bridge.dart';

void main() {
  test('M8 projects companion manifestations onto their exact Court hexes', () {
    final orchestrator = SuroyEndgamePrototypeOrchestrator.create();
    final projection = const SuroyEndgameCourtBridge().project(
      state: orchestrator.state,
      tributeEligibility: orchestrator.tributeEligibility,
    );

    final byBeing = {
      for (final manifestation in projection.manifestations)
        manifestation.beingId: manifestation,
    };
    expect(byBeing['aswang']!.globalHex, 7);
    expect(byBeing['tikbalang']!.globalHex, 14);
    expect(byBeing['duwende']!.globalHex, 21);
    expect(projection.placedManifestations.length, 3);
    expect(
      projection.placedManifestations.every(
        (manifestation) => manifestation.terrainAffinityNames.isNotEmpty,
      ),
      isTrue,
    );
  });
}
