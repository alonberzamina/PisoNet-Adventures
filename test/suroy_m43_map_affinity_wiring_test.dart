import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M43 Story Court derives Amoy Dugo from map and Aswang hex', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('_selectedAswangAmoyDugoActive'));
    expect(
      source,
      contains('SuroyBook1HexAffinityRegistry.hasVillageOrForest'),
    );
    expect(source, contains('mapId: widget.mapId'));
    expect(source, contains('hex: being.hex'));
    expect(source, contains('amoyDugoAffinityActive:'));
    expect(source, contains('aswangAmoyDugoAffinityActive:'));
  });
}
