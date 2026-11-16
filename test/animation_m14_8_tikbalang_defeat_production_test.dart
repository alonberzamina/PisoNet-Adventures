
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/tikbalang_defeat_presentation.dart';

String compact(String value) => value.replaceAll(RegExp(r'\s+'), '');

void main() {
  test('M14.8 defeat staggers collapses and settles', () {
    final early = sampleTikbalangDefeatPresentation(.10, facesRight: true);
    final middle = sampleTikbalangDefeatPresentation(.48, facesRight: true);
    final end = sampleTikbalangDefeatPresentation(.92, facesRight: true);

    expect(early.pose, 'alert');
    expect(middle.y, greaterThan(0));
    expect(middle.effectOpacity, greaterThan(0));
    expect(end.pose, 'idle_1');
    expect(end.scaleY, lessThan(1));
    expect(end.effectOpacity, 0);
  });

  test('M14.8 defeat mirrors by owner', () {
    final right = sampleTikbalangDefeatPresentation(.60, facesRight: true);
    final left = sampleTikbalangDefeatPresentation(.60, facesRight: false);

    expect(right.x, closeTo(-left.x, .0001));
    expect(right.rotation, closeTo(-left.rotation, .0001));
  });

  test('renderer uses defeat production presentation', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    final normalized = compact(source);

    expect(normalized, contains('TikbalangAnimationState.defeat'));
    expect(source, contains('sampleTikbalangDefeatPresentation('));
    expect(source, contains('tikbalangDefeatEffectKey'));
  });

  test('M14.8 preserves approved summon hit and attacks', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    final normalized = compact(source);

    expect(normalized, contains("widget.attackId=='tikbalang_wild_kick'"));
    expect(normalized, contains("widget.attackId=='tikbalang_lost_trail'"));
    expect(source, contains('sampleTikbalangHitPresentation('));
    expect(source, contains('sampleTikbalangSummonPresentation('));
  });
}
