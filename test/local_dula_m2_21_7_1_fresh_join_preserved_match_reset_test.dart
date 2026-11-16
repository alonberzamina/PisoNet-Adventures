import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String compact(String value) => value.replaceAll(RegExp(r'\s+'), '');

void main() {
  test('fresh join clears preserved match state before connecting to a new host', () {
    final source = compact(
      File(
        'lib/features/dula/local/local_dula_lan_session.dart',
      ).readAsStringSync(),
    );

    final joinStart = source.indexOf('Future<void>joinHost({');
    final rejoinStart =
        source.indexOf('Future<void>rejoinPreservedMatch()', joinStart);

    expect(joinStart, greaterThanOrEqualTo(0));
    expect(rejoinStart, greaterThan(joinStart));

    final block = source.substring(joinStart, rejoinStart);

    expect(block, contains('matchSnapshot=null'));
    expect(block, contains('pendingRemoteActions.clear()'));
    expect(block, contains('_receivedActionIds.clear()'));
    expect(block, contains('_committedActionIds.clear()'));
    expect(block, contains('_nextLocalActionSequence=1'));
    expect(block, contains('lastSyncDecision=null'));
    expect(block, contains('localRematchRequested=false'));
    expect(block, contains('peerRematchRequested=false'));
    expect(block, contains('rematchDeclined=false'));
    expect(block, contains('localCourtRuntimeReady=false'));
    expect(block, contains('peerCourtRuntimeReady=false'));
    expect(block, contains('battleStartAuthorized=false'));
    expect(block, contains('authoritativeTurnSeconds=180'));
    expect(block, contains('authoritativeTurnSequence=0'));
    expect(
      block,
      contains(
        '_syncIntegrityState=LocalDulaSyncIntegrityState.synced',
      ),
    );
    expect(block, contains('_lastVerifiedFingerprint=null'));
  });

  test('preserved rejoin path still keeps preserved identity', () {
    final source = compact(
      File(
        'lib/features/dula/local/local_dula_lan_session.dart',
      ).readAsStringSync(),
    );

    final rejoinStart = source.indexOf('Future<void>rejoinPreservedMatch()');
    final abandonStart =
        source.indexOf('Future<void>abandonPreservedMatch()', rejoinStart);

    expect(rejoinStart, greaterThanOrEqualTo(0));
    expect(abandonStart, greaterThan(rejoinStart));

    final block = source.substring(rejoinStart, abandonStart);
    expect(block, contains('_closeTransport(keepIdentity:true)'));
    expect(block, isNot(contains('matchSnapshot=null')));
  });
}
