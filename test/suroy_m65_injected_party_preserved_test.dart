import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M65 does not rewrite injected test/dev party placement', () {
    final source = File(
      'lib/features/suroy/replay/presentation/suroy_replay_court_screen.dart',
    ).readAsStringSync();

    expect(source, contains('final injected = widget.initialParty;'));
    expect(source, contains('final party = injected ??'));
    expect(source.contains('move(runtimeId:'), isFalse);
  });
}
