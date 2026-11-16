
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Test Tray court selector is registry-driven and passes courtId to Dula', () {
    final source = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();
    final compact = source.replaceAll(RegExp(r'\s+'), '');

    expect(
      compact,
      contains('items:BibayCourtManifest.devDulaCourts.map('),
    );
    expect(
      compact,
      contains("key:constValueKey('court-registry-dropdown')"),
    );
    expect(compact, contains('value:selectedCourt.id'));
    expect(
      compact,
      contains('setState(()=>_selectedCourtId=value)'),
    );
    expect(compact, contains('courtId:_selectedCourtId'));
  });
}
