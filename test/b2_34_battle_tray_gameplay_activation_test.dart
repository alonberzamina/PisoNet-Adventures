import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('B2.34 connects Development Battle Tray to approved gameplay actions', () {
    final source = File(
      'lib/features/dula/presentation/dula_court_screen.dart',
    ).readAsStringSync();

    expect(source, contains('final alreadySelected ='));
    expect(source, contains('_match.selectedCoinBeingId == being.id'));
    expect(source, contains('_showBeingCoinActions(being)'));
    expect(source, contains('_match.selectedTrapId == trap.id'));
    expect(source, contains('_showTrapCoinActions(trap)'));
    expect(source, contains('_match.summonSelectedCoin'));
    expect(source, contains('_match.deploySelectedTrap'));
    expect(source, contains('onPass: _match.matchOver ? null : () => _run(_match.passAction)'));
  });
}
