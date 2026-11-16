import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('UI-M20.1 protects compact Book cards after M27 map-selector retirement', () {
    final source = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();

    expect(source, contains('class _SuroyBookCard'));
    expect(source, contains('crossAxisCount: spec.isLandscape ? 3 : 1'));
    expect(source, contains('childAspectRatio: spec.isLandscape ? 1.30 : 1.55'));
    expect(source, contains('Expanded('));
    expect(source, contains("status: 'CONTINUE'"));
    expect(source, isNot(contains('class _SuroyDestinationCard')));
  });
}
