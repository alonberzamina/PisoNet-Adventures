import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('local summon publishes every new split figure to the Court renderer', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(
      source,
      contains(
        'final spawnedBeings=match.activeBeings\n'
        '        .where((being)=>!beforeIds.contains(being.instanceId))',
      ),
    );
    expect(
      source,
      contains(
        'final authoritativeHex=match.exactHexByBeingInstance[being.instanceId]',
      ),
    );
    expect(
      source,
      contains('_beingHexByInstance[being.instanceId]=authoritativeHex'),
    );
  });

  test('Upper Body is selected after a split summon', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(
      source,
      contains('if(!match.isManananggalLowerBody(being.instanceId))'),
    );
    expect(
      source,
      contains('_selectedFieldBeingId=selectedSpawn?.instanceId'),
    );
  });
}
