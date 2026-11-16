import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main(){
  test('M2.20.5 Court rows distinguish waiting from confirmed',(){
    final source=File(
      'lib/features/dula/local/local_dula_lobby_screen.dart',
    ).readAsStringSync();
    expect(source,contains("? 'CONFIRMED'\n                : 'WAITING'"));
    expect(RegExp(r"\? 'CONFIRMED'\s+: 'WAITING'").allMatches(source).length,
        greaterThanOrEqualTo(2));
  });
}
