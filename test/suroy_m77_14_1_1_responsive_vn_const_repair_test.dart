import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M77.14.1.1 responsive VN removes only invalid const contexts', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('fontSize: titleFont'));
    expect(source, contains('fontSize: supportingFont'));

    expect(
      source,
      isNot(contains(
        "children: const <Widget>[\n                Text(\n                  'CHAPTER 16 · SIQUIJOR'",
      )),
    );

    expect(
      source,
      isNot(contains(
        'style: const TextStyle(\n                          color: Color(0xFFD8D0C2),\n                          fontSize: supportingFont',
      )),
    );
  });
}
