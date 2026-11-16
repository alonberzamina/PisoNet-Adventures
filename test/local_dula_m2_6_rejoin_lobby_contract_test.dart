import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M2.6 separates preserved rejoin from fresh room joining', () {
    final session = File(
      'lib/features/dula/local/local_dula_lan_session.dart',
    ).readAsStringSync();
    final lobby = File(
      'lib/features/dula/local/local_dula_lobby_screen.dart',
    ).readAsStringSync();

    expect(session, contains('bool get hasPreservedMatch'));
    expect(session, contains('Future<void> rejoinPreservedMatch()'));
    expect(session, contains('_closeTransport(keepIdentity: true)'));
    expect(session, contains('bool get preservedRecoveryReady'));
    expect(session, contains('if (recovery) _awaitingPreservedRecovery = false'));
    expect(session, contains('Future<void> abandonPreservedMatch()'));
    expect(lobby, contains('PRESERVED DULA · REV'));
    expect(lobby, contains('REJOIN COURT'));
    expect(lobby, contains('ABANDON MATCH'));
    expect(lobby, contains('_scheduleCourtLaunch(force: true)'));
    expect(lobby, contains('session.hasPreservedMatch'));
  });
}
