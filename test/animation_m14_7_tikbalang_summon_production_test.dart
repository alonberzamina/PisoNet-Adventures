import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/tikbalang_summon_presentation.dart';

String compact(String value) => value.replaceAll(RegExp(r'\s+'), '');

void main() {
  test('M14.7 Tikbalang summon rises reveals and settles', () {
    final early =
        sampleTikbalangSummonPresentation(.10, facesRight: true);
    final middle =
        sampleTikbalangSummonPresentation(.46, facesRight: true);
    final end =
        sampleTikbalangSummonPresentation(.95, facesRight: true);

    expect(early.reveal, lessThan(1));
    expect(early.scaleY, lessThan(1));
    expect(middle.effectOpacity, greaterThan(0));
    expect(end.pose, 'idle_1');
    expect(end.reveal, 1);
    expect(end.effectOpacity, 0);
  });

  test('M14.7 summon mirrors horizontal entrance by owner', () {
    final right =
        sampleTikbalangSummonPresentation(.40, facesRight: true);
    final left =
        sampleTikbalangSummonPresentation(.40, facesRight: false);

    expect(right.x, closeTo(-left.x, .0001));
    expect(right.rotation, closeTo(-left.rotation, .0001));
  });

  test('renderer uses Tikbalang summon production presentation', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    final normalized = compact(source);

    expect(normalized, contains('TikbalangAnimationState.summon'));
    expect(source, contains('sampleTikbalangSummonPresentation('));
    expect(source, contains('tikbalangSummonEffectKey'));
  });

  test('M14.7 preserves approved Sipa Ikot and Hit routing', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    final normalized = compact(source);

    expect(
      normalized,
      contains("widget.attackId=='tikbalang_wild_kick'"),
    );
    expect(
      normalized,
      contains("widget.attackId=='tikbalang_lost_trail'"),
    );
    expect(source, contains('sampleTikbalangSipaPresentation('));
    expect(source, contains('sampleTikbalangIkotIkotPresentation('));
    expect(source, contains('sampleTikbalangHitPresentation('));
  });

  test('M14.7 summon effect is before selected marker in Stack', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    final effectIf = source.indexOf(
      'if (tikbalangSummonPresentation != null &&',
    );
    final effectKey = source.indexOf('key: tikbalangSummonEffectKey');
    final selected = source.indexOf('if (widget.selected)');

    expect(effectIf, greaterThanOrEqualTo(0));
    expect(effectKey, greaterThan(effectIf));
    expect(selected, greaterThan(effectKey));
  });
}
