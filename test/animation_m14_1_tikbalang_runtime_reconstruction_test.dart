import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/tikbalang_animation_runtime.dart';

String compact(String value) =>
    value.replaceAll(RegExp(r'\s+'), '');

void main() {
  test('M14.1 Tikbalang runtime defines complete production state model', () {
    expect(
      TikbalangAnimationState.values,
      containsAll(<TikbalangAnimationState>[
        TikbalangAnimationState.idle,
        TikbalangAnimationState.alert,
        TikbalangAnimationState.move,
        TikbalangAnimationState.attack1,
        TikbalangAnimationState.attack2,
        TikbalangAnimationState.special,
        TikbalangAnimationState.hit,
        TikbalangAnimationState.summon,
        TikbalangAnimationState.defeat,
        TikbalangAnimationState.victory,
      ]),
    );
  });

  test('only Idle Alert Move own production base frames in M14.1', () {
    expect(
      tikbalangUsesProductionBaseFrame(TikbalangAnimationState.idle),
      isTrue,
    );
    expect(
      tikbalangUsesProductionBaseFrame(TikbalangAnimationState.alert),
      isTrue,
    );
    expect(
      tikbalangUsesProductionBaseFrame(TikbalangAnimationState.move),
      isTrue,
    );

    for (final state in <TikbalangAnimationState>[
      TikbalangAnimationState.attack1,
      TikbalangAnimationState.attack2,
      TikbalangAnimationState.special,
      TikbalangAnimationState.hit,
      TikbalangAnimationState.summon,
      TikbalangAnimationState.defeat,
      TikbalangAnimationState.victory,
    ]) {
      expect(
        tikbalangUsesProductionBaseFrame(state),
        isFalse,
        reason: '$state must keep legacy/current presentation until its milestone',
      );
    }
  });

  test('renderer has one Tikbalang state/progress foundation', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    final normalized = compact(source);

    expect(
      normalized.contains('finaltikbalangState=widget.defeated'),
      isTrue,
    );
    expect(
      normalized.contains('finaltikbalangProgress=switch(tikbalangState)'),
      isTrue,
    );
    expect(
      normalized.contains(
        'tikbalangUsesProductionBaseFrame(tikbalangState)',
      ),
      isTrue,
    );
    expect(source.contains('TikbalangBaseAnimationState'), isFalse);
  });

  test('Tikbalang base motion does not leak into non-base states', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    final normalized = compact(source);

    for (final field in <String>[
      'x',
      'y',
      'rotation',
      'scaleX',
      'scaleY',
    ]) {
      expect(
        normalized.contains(
          'tikbalangProductionFrameActive?tikbalangMotion.$field',
        ),
        isTrue,
        reason: 'Tikbalang $field must be gated by production base state',
      );
    }
  });

  test('Manananggal flicker-free contract stays intact', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(
      source,
      isNot(contains('ValueKey<String>(manananggalUpperFrameAsset)')),
    );
    expect(source, contains('manananggalMovePoseKey'));
  });
}
