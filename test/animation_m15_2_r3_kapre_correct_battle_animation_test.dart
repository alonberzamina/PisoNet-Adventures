
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/kapre_animation_runtime.dart';

String compact(String value) => value.replaceAll(RegExp(r'\s+'), '');

void main() {
  test('M15.2-R3 uses seven distinctive Kapre poses in both directions', () {
    const root = 'assets/beings/kapre_production_atlas';
    for (final direction in <String>['right', 'left']) {
      for (final pose in <String>[
        'idle_1',
        'idle_2',
        'idle_3',
        'alert',
        'move_1',
        'move_2',
        'move_3',
      ]) {
        final file = File('$root/kapre_${direction}_$pose.png');
        expect(file.existsSync(), isTrue, reason: file.path);
        expect(file.lengthSync(), greaterThan(50000), reason: file.path);
      }
    }
  });

  test('M15.2-R3 production atlas is exposed in pubspec', () {
    expect(
      File('pubspec.yaml').readAsStringSync(),
      contains('assets/beings/kapre_production_atlas/'),
    );
  });

  test('M15.2-R3 renderer consumes base atlas only for Idle Alert Move', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    final normalized = compact(source);

    expect(source, contains("import 'kapre_animation_runtime.dart';"));
    expect(normalized, contains("finalisKapre=widget.beingId=='kapre';"));
    expect(normalized, contains('kapreUsesProductionBaseFrame(kapreState)'));
    expect(source, contains('kapreFrameAsset'));
    expect(source, contains('kapreMovePoseKey'));

    expect(kapreUsesProductionBaseFrame(KapreAnimationState.idle), isTrue);
    expect(kapreUsesProductionBaseFrame(KapreAnimationState.alert), isTrue);
    expect(kapreUsesProductionBaseFrame(KapreAnimationState.move), isTrue);
    expect(kapreUsesProductionBaseFrame(KapreAnimationState.attack1), isFalse);
    expect(kapreUsesProductionBaseFrame(KapreAnimationState.attack2), isFalse);
  });

  test('M15.2-R3 protects completed Tikbalang and Manananggal renderers', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('tikbalangDedicatedRenderActive'));
    expect(source, contains("widget.attackId == 'tikbalang_branch_throw'"));
    expect(
      source,
      isNot(contains('ValueKey<String>(manananggalUpperFrameAsset)')),
    );
  });
}
