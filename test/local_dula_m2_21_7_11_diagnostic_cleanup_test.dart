import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M2.21.7.11 removes temporary diagnostics but preserves working discovery bridge', () {
    final source = File(
      'lib/features/dula/local/local_dula_lan_session.dart',
    ).readAsStringSync();
    final compact = source.replaceAll(RegExp(r'\s+'), '');

    expect(compact, isNot(contains('PISONET_DIAG')));
    expect(compact, isNot(contains('diagAdvertisedFormat')));
    expect(compact, isNot(contains('diagUdpFormat')));

    expect(compact, contains("'hostName':localPlayer?.name??'HOST'"));
    expect(
      compact,
      contains(
        "'trayFormat':LocalDulaTrayFormat.values.firstWhere("
        "(value)=>value.capacity==_advertisedMatchRules.battleTrayCoinLimit,"
        ").name",
      ),
    );

    expect(compact, contains('LocalDulaTrayFormat?_parseAdvertisedTrayFormat'));
    expect(compact, contains('trayFormat:parsedTrayFormat,'));
    expect(
      compact,
      contains(
        'finalfallbackRules=LocalDulaMatchRules.defaults.copyWith('
        'battleTrayCoinLimit:parsedTrayFormat.capacity,);',
      ),
    );
    expect(compact, contains('matchRules:fallbackRules,'));

    expect(compact, contains("'type':'announce'"));
    expect(compact, isNot(contains("'type':'announceContract'")));
  });
}
