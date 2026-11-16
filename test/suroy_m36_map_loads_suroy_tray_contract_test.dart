import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M36 Story Court builds party from persisted Suroy tray', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('SuroyTrayRepository'));
    expect(source, contains('final suroyTray = await widget.trayRepository.load();'));
    expect(source, contains('SuroyTrayPartyBridge().buildParty'));
    expect(source, isNot(contains('kind: SuroyPlayerBeingKind.aswang,')));
  });
}
