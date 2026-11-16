import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/tikbalang_animation_runtime.dart';

String compact(String value) => value.replaceAll(RegExp(r'\s+'), '');

void main() {
  test('Tikbalang runtime resolves Idle Alert Move production poses', () {
    expect(tikbalangPoseName(TikbalangAnimationState.idle, .10), 'idle_1');
    expect(tikbalangPoseName(TikbalangAnimationState.idle, .50), 'idle_2');
    expect(tikbalangPoseName(TikbalangAnimationState.idle, .90), 'idle_3');
    expect(tikbalangPoseName(TikbalangAnimationState.alert, .50), 'alert');
    expect(tikbalangPoseName(TikbalangAnimationState.move, .10), 'move_1');
    expect(tikbalangPoseName(TikbalangAnimationState.move, .50), 'move_2');
    expect(tikbalangPoseName(TikbalangAnimationState.move, .90), 'move_3');
  });

  test('renderer uses reconstructed dedicated Tikbalang routing', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    final normalized = compact(source);

    expect(source, contains("import 'tikbalang_animation_runtime.dart';"));
    expect(
      source,
      isNot(contains("import 'tikbalang_base_animation_presentation.dart';")),
    );
    expect(source, contains('final tikbalangState ='));
    expect(source, contains('final tikbalangProgress ='));
    expect(source, contains('sampleTikbalangMotion('));

    expect(
      normalized.contains(
        'tikbalangDedicatedRenderActive?Image.asset(tikbalangFrameAsset',
      ),
      isTrue,
    );
  });

  test('base animation motion remains gated by production-frame states', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    final normalized = compact(source);

    for (final field in <String>['x', 'y', 'rotation', 'scaleX', 'scaleY']) {
      expect(
        normalized.contains(
          'tikbalangProductionFrameActive?tikbalangMotion.$field',
        ),
        isTrue,
      );
    }
  });
}
