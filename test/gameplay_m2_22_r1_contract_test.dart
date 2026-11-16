import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String compact(String path) =>
    File(path).readAsStringSync().replaceAll(RegExp(r'\s+'), '');

void main() {
  test('M2.22 R1 removes option 1 from Dev and Local Dula', () {
    final devTray = compact('lib/features/home/domain/dev_tray_rules.dart');
    final devRuntime =
        compact('lib/features/dula/domain/dev_dula_runtime_rules.dart');
    final runtime =
        compact('lib/features/dula/domain/dula_runtime_rules.dart');
    final local =
        compact('lib/features/dula/local/local_dula_match_rules.dart');

    expect(devTray, contains('allowedMaxMoveOrAttackPerBeing=<int>[2,3]'));
    expect(local, contains('allowedMaxMoveOrAttackPerBeing=<int>[2,3]'));
    expect(
        devRuntime, contains('const<int>[2,3].contains(maxMoveOrAttackPerBeing)'));
    expect(runtime, contains('const<int>[2,3].contains(maxMoveOrAttackPerBeing)'));
  });

  test('M2.22 R1 structured controller semantics are installed', () {
    final controller =
        compact('lib/features/dula/domain/dula_match_controller.dart');

    expect(controller, contains('effectiveRuntimeRules?.maxMoveOrAttackPerBeing??2'));
    expect(controller, contains('_runtimeBeingBonusUnlocked'));
    expect(controller, contains('rules.maxMoveOrAttackPerBeing==2'));
    expect(controller, contains('devBeingActionsThisTurn(instanceId)>=3'));
  });

  test('M2.22 R1 Quick 5 and Standard 8 production trays are prefilled', () {
    final app = compact('lib/app/app_state.dart');

    expect(app, contains('BattleTrayFormat.quick5:Map<String,int>.from(_defaultQuick5Tray)'));
    expect(app, contains('BattleTrayFormat.standard8:Map<String,int>.from(_defaultStandard8Tray)'));
    expect(app, contains("'being:aswang':2"));
    expect(app, contains("'being:duwende':2"));
    expect(app, contains("'being:sirena':1"));
  });
}
