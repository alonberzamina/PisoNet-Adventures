import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M4.8D.1 Local Create Match no longer forces Court15', () {
    final source = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();

    expect(
      source,
      contains("onTap: () => openPage(context, const LocalDulaLobbyScreen.host())"),
    );
    expect(
      source,
      isNot(contains(
        "LocalDulaLobbyScreen.host(courtSelector: (_) async => HexEngagementRules.courtId)",
      )),
    );
  });

  test('M4.8D.1 Local host selector is optional so full Court screen can open', () {
    final source = File(
      'lib/features/dula/local/local_dula_lobby_screen.dart',
    ).readAsStringSync();

    expect(source, contains('const LocalDulaLobbyScreen.host({'));
    expect(source, contains('this.courtSelector,'));
    expect(source, contains('final LocalDulaCourtSelector? courtSelector;'));
    expect(source, contains('LocalDulaCourtSelectionScreen('));
    expect(source, contains('session.proposeCourt(courtId)'));
  });

  test('M4.8D.1 AI Court screen mapping remains Court15 and Court16', () {
    final source = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();

    expect(source, contains('CourtSelectionPlaceholder()'));
    expect(
      source,
      contains("'SIQUIJOR'=>BibayCourtManifest.siquijorHexCourt15.id"),
    );
    expect(
      source,
      contains("'DAVAO'=>BibayCourtManifest.davaoRegionCourt16.id"),
    );
  });
}
