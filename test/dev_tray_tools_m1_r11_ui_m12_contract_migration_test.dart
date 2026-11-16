
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M1-R11 UI-M12 baseline follows cleaned Dev Test Settings', () {
    final testSource = File(
      'test/ui_m12_consolidated_baseline_contract_test.dart',
    ).readAsStringSync();

    final name =
        'UI-M12 retains approved terminology and cosmetic device rules';
    final start = testSource.indexOf(name);
    expect(start, greaterThanOrEqualTo(0));

    final window = testSource.substring(
      start,
      (start + 1800).clamp(0, testSource.length),
    );

    expect(window, contains("contains('INITIAL ENERGY')"));
    expect(window, isNot(contains("contains('STARTING ALN')")));
  });

  test('M1-R11 preserves case-insensitive Bisig cosmetic terminology', () {
    final testSource = File(
      'test/ui_m12_consolidated_baseline_contract_test.dart',
    ).readAsStringSync();

    expect(
      testSource,
      contains('final approvedUpper = approved.toUpperCase();'),
    );
    expect(
      testSource,
      contains("expect(approvedUpper, contains('BISIG'));"),
    );
    expect(
      testSource,
      contains("expect(approvedUpper, contains('ANGKOL'));"),
    );
  });
}
