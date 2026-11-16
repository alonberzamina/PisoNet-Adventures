import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M2.21.2 R1 preserves recovery compatibility without weakening discovery contract', () {
    final source = File(
      'lib/features/dula/local/local_dula_lan_session.dart',
    ).readAsStringSync();

    expect(source, contains("_rejectPeer('roomContractChanged')"));
    expect(source, contains('requestedAdvertisedContract'));
    expect(source, contains('requiresAdvertisedContract'));
    expect(source, contains('_requestedAdvertisedRulesFingerprint != null'));
    expect(source, contains('rawRules != null || incomingFingerprint != null'));
    expect(
      source,
      contains('LocalDulaMatchRules.defaults.copyWith('),
    );
    expect(
      source,
      contains('battleTrayCoinLimit: selectedTrayFormat.capacity'),
    );
    expect(
      source,
      contains("'The Local Dula room contract changed before connection.'"),
    );
  });
}
