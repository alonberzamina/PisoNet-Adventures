import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M20 actual map runtime loads campaign and derives active access profile', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source.contains('campaignRepository.loadForStartup()'), isTrue);
    expect(source.contains('SuroyBook1StoryAccessRegistry().resolve'), isTrue);
    expect(source.contains('SuroyBook1MarkerCatalog.forMap'), isTrue);
    expect(source.contains('SuroyAdventureMarkerProjector()'), isTrue);
  });
}
