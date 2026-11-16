import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M2.6.2 preserves M2.2 turn authority and M2.6.1 rejoin', () {
    final lobby = File(
      'lib/features/dula/local/local_dula_lobby_screen.dart',
    ).readAsStringSync();
    final session = File(
      'lib/features/dula/local/local_dula_lan_session.dart',
    ).readAsStringSync();

    expect(lobby, contains("'currentPlayerId': match.currentPlayerId"));
    expect(lobby, contains('_activeRole = widget.role'));
    expect(lobby, contains('LocalDulaSessionRegistry.acquire(_activeRole)'));
    expect(lobby, contains('_activeRole = LocalDulaRole.host'));
    expect(lobby, contains('_restoredPreservedSession = session.matchStarted'));
    expect(lobby, contains('requestPreservedMatchRecovery()'));
    expect(session, contains('Future<void> rejoinPreservedMatch()'));
    expect(session, contains("'knownRevision': matchRevision"));
    expect(session, contains("'resumeToken': _resumeToken"));
  });

  test('preserved-match guidance is compile-time constant', () {
    final lobby = File(
      'lib/features/dula/local/local_dula_lobby_screen.dart',
    ).readAsStringSync();
    expect(
      lobby,
      contains(
        "const Text(\n"
        "              'Your Court 15 match is still safe on Maya’s device. '",
      ),
    );
  });
}
