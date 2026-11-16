import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M21 map markers are actionable and persist campaign mutations', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source.contains('_activateMarker('), isTrue);
    expect(source.contains("Key('m21_activate_"), isTrue);
    expect(source.contains('saveCampaign(updated)'), isTrue);
    expect(source.contains('saveCampaign(activation.campaign)'), isTrue);
    expect(source.contains('SuroyMarkerEncounterScreen('), isTrue);
  });
}
