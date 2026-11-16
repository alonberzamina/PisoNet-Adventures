import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('UI-M25 disables overlay shadows throughout Dula vs AI', () {
    final source = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();
    final start = source.indexOf('class DulaAiScreen extends StatefulWidget');
    final end = source.indexOf('class SuroyScreen extends StatelessWidget');

    expect(start, greaterThanOrEqualTo(0));
    expect(end, greaterThan(start));

    final region = source.substring(start, end);
    expect(
      '_AiLayeredFrame(overlayShadow: false, child:'
          .allMatches(region)
          .length,
      greaterThanOrEqualTo(5),
    );
    expect(region, contains('maya_opponent.png'));
    expect(region, contains('diego_opponent.png'));
  });

  test('UI-M25 preserves Dula vs AI interaction contracts', () {
    final source = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();

    expect(source, contains("title: 'DULA VS AI'"));
    expect(source, contains("title: 'TACTICAL DIFFICULTY'"));
    expect(source, contains("label: 'EDIT BATTLE TRAY'"));
    expect(source, contains("label: 'CHANGE COURT'"));
    expect(source, contains("label: 'BEGIN DULA'"));
  });
}
