import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String compact(String value) => value.replaceAll(RegExp(r'\s+'), '');

void main() {
  test('legacy discovery responder sends one announce packet only', () {
    final source = compact(
      File('lib/features/dula/local/local_dula_lan_session.dart')
          .readAsStringSync(),
    );

    final start =
        source.indexOf('Future<void>_startDiscoveryResponder()async');
    final end =
        source.indexOf('void_readAnnouncement(Datagramdatagram)', start);
    expect(start, greaterThanOrEqualTo(0));
    expect(end, greaterThan(start));
    final block = source.substring(start, end);

    expect(block, contains("'type':'announce'"));
    expect(block, contains("'roomCode':roomCode"));
    expect(block, contains("'port':hostPort"));
    expect(block, contains("'hostName':localPlayer?.name??'HOST'"));
    expect(block, contains("'court':_advertisedCourt"));
    expect(block, contains("'trayFormat':LocalDulaTrayFormat.values.firstWhere((value)=>value.capacity==_advertisedMatchRules.battleTrayCoinLimit,).name"));
    expect(block, isNot(contains('announceContract')));
    expect(block, isNot(contains("'matchRules'")));
    expect(block, isNot(contains("'rulesFingerprint'")));
  });

  test('legacy announce immediately makes room visible', () {
    final source = compact(
      File('lib/features/dula/local/local_dula_lan_session.dart')
          .readAsStringSync(),
    );

    final start = source.indexOf('void_readAnnouncement(Datagramdatagram)');
    final end = source.indexOf('void_acceptPeer(Socketsocket)', start);
    final block = source.substring(start, end);

    expect(block, contains("message['type']!='announce'"));
    expect(block, contains('finalroom=LocalDulaDiscoveredRoom('));
    expect(block, contains('discoveredRooms.add(room)'));
    expect(block, contains('notifyListeners()'));
  });

  test('Match Settings are absent from UDP discovery', () {
    final source = compact(
      File('lib/features/dula/local/local_dula_lan_session.dart')
          .readAsStringSync(),
    );

    final start =
        source.indexOf('Future<void>_startDiscoveryResponder()async');
    final end = source.indexOf('void_acceptPeer(Socketsocket)', start);
    final block = source.substring(start, end);

    expect(block, isNot(contains('announceContract')));
    expect(block, isNot(contains('LocalDulaMatchRules.tryFromJson')));
    expect(block, isNot(contains("'matchRules'")));
    expect(block, isNot(contains("'rulesFingerprint'")));
  });

  test('Match Settings remain available after socket connection', () {
    final source = compact(
      File('lib/features/dula/local/local_dula_lan_session.dart')
          .readAsStringSync(),
    );

    expect(source, contains("'matchRules':selectedMatchRules.toJson()"));
    expect(source, contains("'rulesFingerprint':selectedMatchRules.fingerprint"));
    expect(source, contains('LocalDulaMatchRules.tryFromJson(rawRules)'));
  });
}
