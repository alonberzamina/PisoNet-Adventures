
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/tikbalang_victory_presentation.dart';

String compact(String value) => value.replaceAll(RegExp(r'\s+'), '');

void main() {
  test('M14.9 victory rises flourishes and settles', () {
    final early =
        sampleTikbalangVictoryPresentation(.12, facesRight: true);
    final middle =
        sampleTikbalangVictoryPresentation(.44, facesRight: true);
    final end =
        sampleTikbalangVictoryPresentation(.94, facesRight: true);

    expect(early.pose, 'alert');
    expect(middle.effectOpacity, greaterThan(0));
    expect(end.pose, 'idle_1');
    expect(end.effectOpacity, 0);
  });

  test('M14.9 victory mirrors by owner', () {
    final right =
        sampleTikbalangVictoryPresentation(.42, facesRight: true);
    final left =
        sampleTikbalangVictoryPresentation(.42, facesRight: false);

    expect(right.x, closeTo(-left.x, .0001));
    expect(right.rotation, closeTo(-left.rotation, .0001));
  });

  test('renderer uses Tikbalang victory production presentation', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    final normalized = compact(source);

    expect(normalized, contains('TikbalangAnimationState.victory'));
    expect(source, contains('sampleTikbalangVictoryPresentation('));
    expect(source, contains('tikbalangVictoryEffectKey'));
  });

  test('M14.9 preserves Hagis-Sanga and previous attacks', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    final normalized = compact(source);

    expect(normalized, contains("widget.attackId=='tikbalang_wild_kick'"));
    expect(normalized, contains("widget.attackId=='tikbalang_lost_trail'"));
    expect(normalized, contains("widget.attackId=='tikbalang_branch_throw'"));
    expect(source, contains('sampleTikbalangHagisSangaPresentation('));
  });
}
