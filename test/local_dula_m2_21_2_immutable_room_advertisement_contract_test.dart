import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String compact(String value) => value.replaceAll(RegExp(r'\s+'), '');

void main() {
  test('M2.21.2 room contract is carried by connected handshake, not UDP discovery', () {
    final source = compact(
      File('lib/features/dula/local/local_dula_lan_session.dart')
          .readAsStringSync(),
    );

    final responderStart =
        source.indexOf('Future<void>_startDiscoveryResponder()async');
    final readerStart =
        source.indexOf('void_readAnnouncement(Datagramdatagram)', responderStart);
    final acceptStart =
        source.indexOf('void_acceptPeer(Socketsocket)', readerStart);

    expect(responderStart, greaterThanOrEqualTo(0));
    expect(readerStart, greaterThan(responderStart));
    expect(acceptStart, greaterThan(readerStart));

    final responder = source.substring(responderStart, readerStart);
    final reader = source.substring(readerStart, acceptStart);

    expect(responder, contains("'type':'announce'"));
    expect(responder, contains("'court':_advertisedCourt"));
    expect(responder, contains("'trayFormat':LocalDulaTrayFormat.values.firstWhere((value)=>value.capacity==_advertisedMatchRules.battleTrayCoinLimit,).name"));
    expect(responder, isNot(contains("'matchRules'")));
    expect(responder, isNot(contains("'rulesFingerprint'")));

    expect(reader, contains("message['type']!='announce'"));
    expect(reader, contains('discoveredRooms.add(room)'));

    expect(source, contains("'matchRules':selectedMatchRules.toJson()"));
    expect(
      source,
      contains("'rulesFingerprint':selectedMatchRules.fingerprint"),
    );
  });

  test('M2.21.2 verified contract is preserved in authoritative match state', () {
    final source = compact(
      File('lib/features/dula/local/local_dula_lan_session.dart')
          .readAsStringSync(),
    );

    expect(
      source,
      contains("'matchRules':selectedMatchRules.toJson()"),
    );
    expect(
      source,
      contains("'rulesFingerprint':selectedMatchRules.fingerprint"),
    );
    expect(source, contains('LocalDulaMatchRules.tryFromJson(rawRules)'));
    expect(source, contains('state[\'rulesFingerprint\']!=rules.fingerprint'));
  });
}
