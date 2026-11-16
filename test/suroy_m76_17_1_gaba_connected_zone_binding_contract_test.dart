import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.17.1 threads GABA identity through the private connected zone', () {
    final source = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    final zoneStart = source.indexOf(
      'class _ConnectedZone extends StatelessWidget',
    );
    expect(zoneStart, greaterThanOrEqualTo(0));

    final zone = source.substring(zoneStart);
    expect(zone, contains('required this.gabaManifestationInstanceIds'));
    expect(zone, contains('final Set<String> gabaManifestationInstanceIds;'));
    expect(zone, contains('enabled:gabaManifestationInstanceIds.contains'));

    expect(
      source,
      contains(
        'gabaManifestationInstanceIds:gabaManifestationInstanceIds',
      ),
    );
  });
}
