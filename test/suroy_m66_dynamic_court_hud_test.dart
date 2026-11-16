import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M66 Court HUD is objective-aware instead of Lost-Key hardcoded', () {
    final source = File(
      'lib/features/suroy/replay/presentation/suroy_replay_court_screen.dart',
    ).readAsStringSync();

    expect(source, contains("Key('m66_court_objective_status')"));
    expect(source, contains("Key('m66_objective_action')"));
    expect(source, contains('shortHud(court.session)'));
    expect(source, isNot(contains("title: const Text('GABA INCURSION - LOST KEY')")));
  });
}
