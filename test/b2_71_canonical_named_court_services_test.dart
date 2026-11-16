
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('named Court services remain used by production paths', () {
    final source = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();
    final compact = source.replaceAll(RegExp(r'\s+'), '');

    expect(compact, contains('BibayCourtManifest.byId(_selectedCourtId)'));
    expect(
      compact,
      contains('BibayCourtManifest.devDulaCourts.map('),
    );
    expect(
      compact,
      contains('BibayCourtManifest.siquijorHexCourt15.id'),
    );
    expect(compact, contains('BibayCourtManifest.defaultCourtId'));
  });
}
