import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M65 Court shows a neutral arrival edge marker', () {
    final source = File(
      'lib/features/suroy/replay/presentation/suroy_replay_court_screen.dart',
    ).readAsStringSync();

    expect(source, contains("Key('m65_entry_edge_indicator')"));
    expect(source, contains("'ARRIVAL'"));
    expect(source, contains('_entryPlacement.entersFromTop'));
    expect(source, contains('_entryPlacement.entersFromBottom'));
  });
}
