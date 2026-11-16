import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String compact(String value) => value.replaceAll(RegExp(r'\s+'), '');

void main() {
  test('M2.21.7.2 discovery visibility is independent of Match Settings', () {
    final source = compact(
      File('lib/features/dula/local/local_dula_lan_session.dart')
          .readAsStringSync(),
    );

    final start = source.indexOf('void_readAnnouncement(Datagramdatagram)');
    final end = source.indexOf('void_acceptPeer(Socketsocket)', start);
    expect(start, greaterThanOrEqualTo(0));
    expect(end, greaterThan(start));
    final block = source.substring(start, end);

    expect(block, contains("message['type']!='announce'"));
    expect(block, contains('discoveredRooms.add(room)'));
    expect(block, isNot(contains('LocalDulaMatchRules.tryFromJson')));
    expect(block, isNot(contains('rulesFingerprint')));
  });

  test('legacy discovered room has no verified Match Settings contract', () {
    final source = compact(
      File('lib/features/dula/local/local_dula_lan_session.dart')
          .readAsStringSync(),
    );

    expect(
      source,
      contains('boolgethasVerifiedMatchContract=>advertisedRulesFingerprint!=null'),
    );
    expect(
      source,
      contains(
        '_requestedAdvertisedRulesFingerprint=advertisedRoom?.hasVerifiedMatchContract==true?advertisedRoom!.contractFingerprint:null',
      ),
    );
  });

  test('connected helloAck still validates production Match Settings', () {
    final source = compact(
      File('lib/features/dula/local/local_dula_lan_session.dart')
          .readAsStringSync(),
    );

    expect(source, contains("'matchRules':selectedMatchRules.toJson()"));
    expect(source, contains("'rulesFingerprint':selectedMatchRules.fingerprint"));
    expect(
      source,
      contains(
        'finalsuppliedContractValid=incomingRules!=null&&incomingFingerprint==incomingRules.fingerprint',
      ),
    );
    expect(
      source,
      contains("'ThehostsuppliedaninvalidLocalDulamatchcontract.'"),
    );
  });

  test('fresh join reset remains independent of discovery contract', () {
    final source = compact(
      File('lib/features/dula/local/local_dula_lan_session.dart')
          .readAsStringSync(),
    );

    expect(source, contains('matchSnapshot=null'));
    expect(source, contains('pendingRemoteActions.clear()'));
    expect(source, contains('_receivedActionIds.clear()'));
    expect(source, contains('_committedActionIds.clear()'));
    expect(source, contains('_lastVerifiedFingerprint=null'));
  });
}
