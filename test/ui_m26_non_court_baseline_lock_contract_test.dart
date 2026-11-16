import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  late String source;

  setUpAll(() {
    source = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();
  });

  test('UI-M26 locks the approved non-Court artwork baseline', () {
    expect(
      source,
      contains('assets/ui/mockup_graphics/suroy_map/siquijor_journey.png'),
    );
    expect(
      source,
      contains('assets/ui/mockup_graphics/suroy_map/davao_journey.png'),
    );
    expect(
      source,
      contains('assets/ui/mockup_graphics/suroy_map/biringan_locked.png'),
    );
    expect(source, contains('maya_opponent.png'));
    expect(source, contains('diego_opponent.png'));
    expect(source, contains('Widget _suroyTrayDevice(BuildContext context)'));
    expect(
      RegExp(r'overlayShadow: false').allMatches(source).length,
      greaterThanOrEqualTo(7),
    );
  });

  test('UI-M26 locks existing actions without creating new screens', () {
    expect(source, contains('class CourtSelectionPlaceholder'));
    expect(source, contains("'CONFIRM \$selectedCourt'"));
    expect(source, contains("label: 'CHANGE DEVICE'"));
    expect(source, contains("title: 'DULA VS AI'"));
    expect(source, contains("title: 'TACTICAL DIFFICULTY'"));
    expect(source, contains("label: 'EDIT BATTLE TRAY'"));
    expect(source, contains("label: 'CHANGE COURT'"));
    expect(source, contains("label: 'BEGIN DULA'"));
  });
}
