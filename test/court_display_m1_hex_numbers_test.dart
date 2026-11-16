import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final source = File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('Court Display M1.2 adds approved HEX NUMBERS row', () {
    expect(
      source,
      contains("_toggle('HEX NUMBERS',showHexNumbers,onHexNumbers)"),
    );
    expect(source, contains('showHexNumbers:_showHexNumbers'));
    expect(source, contains('onHexNumbers:_setHexNumbers'));
  });

  test('Court Display M1.2 persists preference with default OFF', () {
    expect(
      source,
      contains("_showHexNumbersKey='pisonet.court.show_hex_numbers'"),
    );
    expect(source, contains('bool _showHexNumbers=false;'));
    expect(source, contains('_showHexNumbers=hexNumbers??false'));
    expect(
      source,
      contains(
        'SharedPreferencesAsync().setBool(B1ForestTerrainPrototypeScreen._showHexNumbersKey,value)',
      ),
    );
  });

  test('Court Display M1.2 routes numbers through shared exact-hex renderer', () {
    expect(source, contains('required this.showHexNumbers'));
    expect(source, contains('if(usesHexEngagement && showHexNumbers)'));
    expect(
      source,
      contains('HexEngagementRules.displayNumber(index*6+local)'),
    );
  });

  test('Court Display M1.2 is presentation-only', () {
    expect(source, isNot(contains('_showHexNumbers && _liveMatch')));
    expect(source, isNot(contains('_showHexNumbers && _isNetworkCourt')));
    expect(source, isNot(contains('showHexNumbers:widget.localDulaSession')));
  });
}
