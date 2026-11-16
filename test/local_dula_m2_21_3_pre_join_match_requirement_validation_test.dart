import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String compact(String value) => value.replaceAll(RegExp(r'\s+'), '');

void main() {
  test('verified advertised contract may block invalid tray before transport', () {
    final source = compact(
      File('lib/features/dula/local/local_dula_lan_session.dart')
          .readAsStringSync(),
    );

    expect(
      source,
      contains(
        'advertisedRoom?.hasVerifiedMatchContract==true&&!meetsMatchRequirements(',
      ),
    );
    expect(
      source,
      contains(
        "'YourBattleTraydoesnotsatisfythisLocalDularoomrequirement.'",
      ),
    );
  });

  test('legacy discovery cannot block join before connected validation', () {
    final source = compact(
      File('lib/features/dula/local/local_dula_lan_session.dart')
          .readAsStringSync(),
    );

    expect(
      source,
      contains(
        '_requestedAdvertisedRulesFingerprint=advertisedRoom?.hasVerifiedMatchContract==true?advertisedRoom!.contractFingerprint:null',
      ),
    );
  });

  test('host independently validates incoming tray during hello', () {
    final source = compact(
      File('lib/features/dula/local/local_dula_lan_session.dart')
          .readAsStringSync(),
    );

    expect(
      source,
      contains(
        '!matchStarted&&!meetsMatchRequirements(incomingPlayer,_advertisedMatchRules,_advertisedTrayFormat,)',
      ),
    );
    expect(source, contains("_rejectPeer('trayRequirementsNotMet')"));
  });

  test('tray validation still checks exact manifest integrity', () {
    final source = compact(
      File('lib/features/dula/local/local_dula_lan_session.dart')
          .readAsStringSync(),
    );

    expect(source, contains('validateTrayManifest('));
    expect(source, contains('fingerprintTray(manifest.tray)==manifest.trayFingerprint'));
    expect(source, contains("entry.key.startsWith('being:')"));
  });
}
