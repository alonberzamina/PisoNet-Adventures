import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M19 actual map screen wires fog, movement, and persistence', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source.contains('SuroyFogOfWarOverlay('), isTrue);
    expect(source.contains('SuroyHexVisibilityService().visibleWithin'), isTrue);
    expect(source.contains('commitVisibleDiscovery'), isTrue);
    expect(source.contains('widget.repository.save(state)'), isTrue);
    expect(source.contains("Key('m19_blocked_hex_feedback')"), isTrue);
    expect(source.contains("Key('m19_current_hex')"), isTrue);
  });
}
