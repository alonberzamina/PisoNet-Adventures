import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M4.8E obsolete CourtDefinition chooser dependency remains removed', () {
    final ai = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();
    final local = File(
      'lib/features/dula/local/local_dula_lobby_screen.dart',
    ).readAsStringSync();

    expect(
      ai,
      isNot(contains("import '../../dula/domain/court_definition.dart';")),
    );
    expect(
      local,
      isNot(contains("import '../domain/court_definition.dart';")),
    );

    expect(ai, contains('CourtSelectionPlaceholder()'));
    expect(
      ai,
      contains("'SIQUIJOR'=>BibayCourtManifest.siquijorHexCourt15.id"),
    );
    expect(
      ai,
      contains("'DAVAO'=>BibayCourtManifest.davaoRegionCourt16.id"),
    );

    expect(local, contains('class LocalDulaCourtSelectionScreen'));
    expect(local, contains("id: 'siquijor_hex_15'"));
    expect(local, contains("id: 'court_16_davao_region'"));
  });
}
