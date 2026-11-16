import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String compact(String value) => value.replaceAll(RegExp(r'\s+'), '');

void main() {
  test('host settings survive connected handshake and authoritative snapshot', () {
    final source = compact(
      File('lib/features/dula/local/local_dula_lan_session.dart')
          .readAsStringSync(),
    );

    expect(source, contains('selectedMatchRules=resolvedRules'));
    expect(source, contains('_advertisedMatchRules=selectedMatchRules'));

    // Discovery remains the known-good legacy transport.
    final responderStart =
        source.indexOf('Future<void>_startDiscoveryResponder()async');
    final readerStart =
        source.indexOf('void_readAnnouncement(Datagramdatagram)', responderStart);
    final responder = source.substring(responderStart, readerStart);
    expect(responder, isNot(contains("'matchRules'")));
    expect(responder, isNot(contains("'rulesFingerprint'")));

    // Match Settings move after transport establishment.
    expect(source, contains("'matchRules':selectedMatchRules.toJson()"));
    expect(source, contains("'rulesFingerprint':selectedMatchRules.fingerprint"));

    // Authoritative state preserves the same contract.
    expect(
      source,
      contains(
        "finalfrozenState=<String,Object?>{...initialState,'matchRules':selectedMatchRules.toJson(),'rulesFingerprint':selectedMatchRules.fingerprint,}",
      ),
    );
  });

  test('runtime rules are restored from authoritative state', () {
    final source = compact(
      File('lib/features/dula/local/local_dula_lan_session.dart')
          .readAsStringSync(),
    );

    expect(source, contains('LocalDulaMatchRules.tryFromJson(rawRules)'));
    expect(source, contains('selectedMatchRules=rules'));
    expect(
      source,
      contains('format.capacity==rules.battleTrayCoinLimit'),
    );
  });
}
