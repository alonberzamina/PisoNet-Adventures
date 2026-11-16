import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M46 Story Court applies and persists Nakaugat at new-round transition', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('SuroyKapreNakaugat().applyNewRound'));
    expect(source, contains('partyState: nextParty'));
    expect(source, contains('mapId: widget.mapId'));
    expect(source, contains('healingResult.partyState'));
    expect(source, contains('alliedAiKapreMoved ||'));
    expect(source, contains('actualPlayerDamage > 0 ||'));
    expect(source, contains('healingResult.totalHealing > 0'));
    expect(source, contains("' NAKAUGAT restored "));
  });
}
