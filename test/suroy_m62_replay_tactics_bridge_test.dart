import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M62 Replay Court supplies tactical directives', () {
    final source=File('lib/features/suroy/replay/domain/suroy_replay_court_runtime.dart').readAsStringSync();
    expect(source,contains('gabaTactics.build('));
    expect(source,contains('carrierBeingId: state.session.carrierBeingId'));
    expect(source,contains('tactics: tacticalDirectives'));
  });
}
