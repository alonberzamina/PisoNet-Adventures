
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test("Dev's Tray dropdown uses the development Court registry", () {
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
    expect(
      compact,
      contains('value:selectedCourt.id'),
    );
  });

  test('Court 15 remains the default Dev Test Tray Court', () {
    final source = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();
    final compact = source.replaceAll(RegExp(r'\s+'), '');

    expect(
      compact,
      contains(
        'widget.testTray?BibayCourtManifest.siquijorHexCourt15.id:'
        'BibayCourtManifest.defaultCourtId',
      ),
    );
  });
}
