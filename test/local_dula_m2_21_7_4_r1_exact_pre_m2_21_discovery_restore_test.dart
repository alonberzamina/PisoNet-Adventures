import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String compact(String value) => value.replaceAll(RegExp(r'\s+'), '');

void main() {
  test('M2.21.7.4 R1 restores exact pre-M2.21 discovery contract', () {
    final source = compact(
      File(
        'lib/features/dula/local/local_dula_lan_session.dart',
      ).readAsStringSync(),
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
    expect(responder, isNot(contains('announceContract')));
    expect(responder, isNot(contains("'matchRules'")));
    expect(responder, isNot(contains("'rulesFingerprint'")));

    expect(reader, contains("message['type']!='announce'"));
    expect(reader, contains('discoveredRooms.add(room)'));
    expect(reader, isNot(contains('LocalDulaMatchRules.tryFromJson')));
  });

  test('M2.21.7.4 R1 rules gating cannot block legacy discovery join', () {
    final source = compact(
      File(
        'lib/features/dula/local/local_dula_lan_session.dart',
      ).readAsStringSync(),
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
        'finalrequestedAdvertisedContract=requestedRulesFingerprint!=null',
      ),
    );
  });

  test('M2.21.7.4 R1 Match Settings remain connected-handshake metadata', () {
    final source = compact(
      File(
        'lib/features/dula/local/local_dula_lan_session.dart',
      ).readAsStringSync(),
    );

    expect(source, contains("'matchRules':selectedMatchRules.toJson()"));
    expect(
      source,
      contains("'rulesFingerprint':selectedMatchRules.fingerprint"),
    );
  });
}
