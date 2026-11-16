import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

void main() {
  test('M4.8A Court15 and Court16 are playable Dev Dula Courts', () {
    final ids = BibayCourtManifest.devDulaCourts.map((court) => court.id).toSet();
    expect(ids, contains(BibayCourtManifest.siquijorHexCourt15.id));
    expect(ids, contains(BibayCourtManifest.davaoRegionCourt16.id));
  });

  test('M4.8A Dula vs AI exposes Court15 and Court16 selection', () {
    final source = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();

    expect(source, contains('Future<void> _selectAiCourt()async'));
    expect(source, contains('BibayCourtManifest.siquijorHexCourt15'));
    expect(source, contains('BibayCourtManifest.davaoRegionCourt16'));
    expect(source, contains("label: 'CHANGE COURT'"));
    expect(source, contains('onPressed: _selectAiCourt'));
    expect(source, contains('saved.courtId==selectedCourtId'));
    expect(
      source,
      isNot(contains('Dula vs AI now trains on Siquijor Court 15.')),
    );
  });

  test('M4.8A Local Dula host selector exposes Court15 and Court16', () {
    final source = File(
      'lib/features/dula/local/local_dula_lobby_screen.dart',
    ).readAsStringSync();

    expect(source, contains('Future<void> _selectCourt() async'));
    expect(source, contains("id: 'siquijor_hex_15'"));
    expect(source, contains("id: 'court_16_davao_region'"));
    expect(source, contains('session.proposeCourt(courtId)'));
    expect(source, isNot(contains("? 'siquijor_hex_15'")));
  });

  test('M4.8A Local Dula transport and synchronized launch contracts stay intact', () {
    final source = File(
      'lib/features/dula/local/local_dula_lobby_screen.dart',
    ).readAsStringSync();

    for (final marker in <String>[
      'session.proposeCourt(',
      'session.beginAuthoritativeMatch(',
      "'courtId': courtId",
      'initialNetworkMatchSnapshot: matchJson',
      'localDulaSession: session',
    ]) {
      expect(source, contains(marker), reason: marker);
    }
  });
}
