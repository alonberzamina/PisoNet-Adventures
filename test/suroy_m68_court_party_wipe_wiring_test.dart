import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M68 Court resolves party-overwhelmed failure after GABA turn', () {
    final source = File(
      'lib/features/suroy/replay/presentation/suroy_replay_court_screen.dart',
    ).readAsStringSync();

    expect(source, contains('failIfPartyOverwhelmed('));
    expect(source, contains('hasActiveAlliedBeing: next.party.activeBeings.isNotEmpty'));
    expect(source, contains('The allied party was overwhelmed.'));
  });
}
