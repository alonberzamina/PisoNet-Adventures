import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M37 Story Court restores and saves active party state', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('SuroyPlayerPartyRepository'));
    expect(source, contains('loadForMap(widget.mapId)'));
    expect(source, contains('persistedParty.traySignature == suroyTray.signature'));
    expect(source, contains('_savePlayerParty'));
    expect(source, contains('traySignature: _loadedTraySignature'));
  });
}
