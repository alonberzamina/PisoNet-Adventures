
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('B2.105 Dev Tray keeps Type 1 internally after visible affinity cleanup', () {
    final source = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();
    final compact = source.replaceAll(RegExp(r'\s+'), '');

    expect(
      compact,
      contains(
        'finalAffinityEffectType_affinityEffectType='
        'AffinityEffectType.type1;',
      ),
    );
    expect(
      compact,
      contains('affinityEffectType:_affinityEffectType'),
    );

    final trayStart =
        source.indexOf('class _TrayScreenState extends State<TrayScreen>');
    final trayEnd =
        source.indexOf('class _BattleTrayValidationItem', trayStart);
    expect(trayStart, greaterThanOrEqualTo(0));
    expect(trayEnd, greaterThan(trayStart));

    final tray = source.substring(trayStart, trayEnd);
    expect(tray, isNot(contains("'AFFINITY'")));
    expect(tray, isNot(contains('AffinityEffectType.values')));
    expect(tray, isNot(contains("'TYPE 1'")));
    expect(tray, isNot(contains("'TYPE 2'")));
  });
}
