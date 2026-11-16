import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Join lobby always exposes a guarded Host switch', () {
    final lobby = File(
      'lib/features/dula/local/local_dula_lobby_screen.dart',
    ).readAsStringSync();

    expect(
      lobby,
      contains(
        'if (_activeRole == LocalDulaRole.join &&\n'
        '                    !_showPreservedJoin)',
      ),
    );
    expect(lobby, contains('_freshHostSwitch()'));
    expect(lobby, contains('CREATE A NEW LOCAL DULA'));
    expect(lobby, contains('LEAVE DULA · CREATE NEW ROOM'));
    expect(lobby, contains('onPressed: _confirmStartFreshLocalDula'));
  });

  test('Host switch confirmation matches current connection risk', () {
    final lobby = File(
      'lib/features/dula/local/local_dula_lobby_screen.dart',
    ).readAsStringSync();

    expect(lobby, contains('final connected = session.isConnected'));
    expect(lobby, contains('final preserved = session.hasPreservedMatch'));
    expect(lobby, contains('LEAVE THIS DULA AND BECOME HOST?'));
    expect(lobby, contains('STAY IN DULA'));
    expect(lobby, contains('KEEP SAVED MATCH'));
    expect(lobby, contains('KEEP SEARCHING'));
    expect(lobby, contains('CREATE NEW ROOM'));
    expect(lobby, contains('START NEW DULA'));
  });

  test('confirmed switch clears Local Dula before opening a fresh Host', () {
    final lobby = File(
      'lib/features/dula/local/local_dula_lobby_screen.dart',
    ).readAsStringSync();

    expect(lobby, contains('await session.abandonPreservedMatch()'));
    expect(lobby, contains('LocalDulaSessionRegistry.reassign('));
    expect(lobby, contains('_activeRole = LocalDulaRole.host'));
    expect(lobby, contains('await session.startHosting(player: _manifest)'));
  });
}
