import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M4.8F.1 Local Dula Court selector uses encoding-safe text', () {
    final source = File(
      'lib/features/dula/local/local_dula_lobby_screen.dart',
    ).readAsStringSync();

    expect(source, contains(r"MYSTIC ISLAND \u00B7 3 \u00D7 10 EXACT-HEX"));
    expect(source, contains(r"HIGHLAND FRONTIER \u00B7 3 \u00D7 10 EXACT-HEX"));
    expect(source, contains(r"'${court.location} \u2014 ${court.name}'"));

    expect(source, isNot(contains('Â·')));
    expect(source, isNot(contains('Ã—')));
    expect(source, isNot(contains('â€”')));
  });

  test('M4.8F.1 Local Create Match advertises Court selectable', () {
    final source = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();

    expect(
      source,
      contains(
        "_DulaSetupCard(icon: Icons.add_circle_outline, title: 'CREATE MATCH', subtitle: 'Host a nearby match', badge: 'COURT SELECTABLE'",
      ),
    );
  });

  test('M4.8F.1 Dula vs AI exact-hex detail is encoding-safe', () {
    final source = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();

    expect(source, contains(r"\u00B7 3 \u00D7 10 EXACT-HEX PLAY"));
  });
}
