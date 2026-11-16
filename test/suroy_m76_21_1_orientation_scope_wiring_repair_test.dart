import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.21.1 passes facing overrides from seamless court into connected zone', () {
    final source = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(
      source,
      contains(
        'activeBeings:activeBeings,\n'
        '                facesRightOverrideByInstance:facesRightOverrideByInstance,\n'
        '                gabaManifestationInstanceIds:gabaManifestationInstanceIds,',
      ),
    );

    final connectedZoneStart = source.indexOf('class _ConnectedZone extends StatelessWidget');
    expect(connectedZoneStart, greaterThanOrEqualTo(0));
    final connectedZone = source.substring(connectedZoneStart);

    expect(
      connectedZone,
      contains('required this.facesRightOverrideByInstance,'),
    );
    expect(
      connectedZone,
      contains('final Map<String, bool> facesRightOverrideByInstance;'),
    );
    expect(
      connectedZone,
      contains(
        'facesRightOverrideByInstance[\n'
        '                                    being.instanceId\n'
        '                                  ]',
      ),
    );
  });

  test('M76.21.1 keeps normal Dula facing fallback in BeingBattleFigure', () {
    final source = File(
      'lib/features/suroy/pixel_parity/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(
      source,
      contains("widget.facesRightOverride ?? widget.ownerId == 'player_a'"),
    );
  });

  test('M76.21.1 keeps GABA facing computation in Suroy parity wrapper', () {
    final source = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'dula_court_presentation_parity.dart',
    ).readAsStringSync();

    expect(source, contains('bool? _gabaFacingTowardKapre('));
    expect(source, contains('Map<String, bool> get _facesRightOverrideByInstance'));
    expect(source, contains('return gabaX < kapreX;'));
  });
}
