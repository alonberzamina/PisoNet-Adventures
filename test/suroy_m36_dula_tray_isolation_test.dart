import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/tray/data/suroy_tray_repository.dart';

void main() {
  test('M36 persisted Suroy tray is not the Dula AppState tray', () {
    expect(SuroyTrayRepository.storageKey, 'pisonet.suroy.tray.v1');
    expect(SuroyTrayRepository.storageKey.contains('battle_tray'), isFalse);

    final repository = File(
      'lib/features/suroy/tray/data/suroy_tray_repository.dart',
    ).readAsStringSync();
    final bridge = File(
      'lib/features/suroy/tray/domain/suroy_tray_party_bridge.dart',
    ).readAsStringSync();

    expect(repository.contains('AppState'), isFalse);
    expect(repository.contains('BattleTrayFormat'), isFalse);
    expect(bridge.contains('DulaMatchController'), isFalse);
  });
}
