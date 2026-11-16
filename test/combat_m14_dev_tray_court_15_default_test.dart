
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test("Dev's Tray defaults to Court 15 while Battle Tray keeps Court 01", () {
    final source = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();
    final compact = source.replaceAll(RegExp(r'\s+'), '');

    expect(
      compact,
      contains(
        '_selectedCourtId=widget.testTray?'
        'BibayCourtManifest.siquijorHexCourt15.id:'
        'BibayCourtManifest.defaultCourtId;',
      ),
    );

    expect(
      compact,
      contains('items:BibayCourtManifest.devDulaCourts.map('),
    );
  });
}
