import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('UI-M24 Suroy Tray displays the equipped device artwork', () {
    final source = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();

    expect(source, contains('Widget _suroyTrayDevice(BuildContext context)'));
    expect(source, contains('final state = AppStateScope.of(context);'));
    expect(source, contains('name: state.equippedSummoningDevice'));
    expect(source, contains('state.equippedSummoningDevice.toUpperCase()'));
    expect(source, contains("'ACTIVE SUMMONING DEVICE'"));
  });

  test('UI-M24 preserves the Suroy Tray device rules and action', () {
    final source = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();

    expect(source, contains("StatusBadge(label: 'COSMETIC ONLY')"));
    expect(
      source,
      contains(
        "'Never changes ALN, Coin legality, capacity, rank, or gameplay.'",
      ),
    );
    expect(source, contains("label: 'CHANGE DEVICE'"));
    expect(source, contains('openPage(context, const SummoningDeviceScreen())'));
  });
}
