import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M4.8B.1 Dula vs AI reuses existing CourtSelectionPlaceholder', () {
    final source = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();

    expect(source, contains('CourtSelectionPlaceholder()'));
    expect(source, contains("'SIQUIJOR'=>BibayCourtManifest.siquijorHexCourt15.id"));
    expect(source, contains("'DAVAO'=>BibayCourtManifest.davaoRegionCourt16.id"));
    expect(source, isNot(contains('for(final court in <CourtDefinition>[')));
  });

  test('M4.8B.1 Local Dula has dedicated Court selection screen', () {
    final source = File(
      'lib/features/dula/local/local_dula_lobby_screen.dart',
    ).readAsStringSync();

    expect(source, contains('class LocalDulaCourtSelectionScreen'));
    expect(source, contains('CHOOSE THE BATTLE GROUND'));
    expect(source, contains('COURT 15'));
    expect(source, contains('COURT 16'));
    expect(source, contains('assets/courts/approved_siquijor_map_v2.png'));
    expect(source, contains('assets/courts/davao_region_court_16.png'));
    expect(source, contains('LocalDulaCourtSelectionScreen('));
    expect(source, contains('session.proposeCourt(courtId)'));
    expect(source, isNot(contains('for(final court in <CourtDefinition>[')));
  });

  test('M4.8B.1 Local Dula synchronization architecture is preserved', () {
    final source = File(
      'lib/features/dula/local/local_dula_lobby_screen.dart',
    ).readAsStringSync();

    for (final marker in <String>[
      'session.proposeCourt(courtId)',
      'session.beginAuthoritativeMatch(',
      "'courtId': courtId",
      'initialNetworkMatchSnapshot: matchJson',
      'localDulaSession: session',
    ]) {
      expect(source, contains(marker), reason: marker);
    }
  });
}
