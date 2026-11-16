
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/tikbalang_hagis_sanga_presentation.dart';

String compact(String value) => value.replaceAll(RegExp(r'\s+'), '');

void main() {
  test('M14.5-R1 Hagis-Sanga winds up throws returns and recovers', () {
    final windup =
        sampleTikbalangHagisSangaPresentation(.12, facesRight: true);
    final outbound =
        sampleTikbalangHagisSangaPresentation(.48, facesRight: true);
    final returning =
        sampleTikbalangHagisSangaPresentation(.66, facesRight: true);
    final end =
        sampleTikbalangHagisSangaPresentation(.94, facesRight: true);

    expect(windup.projectileVisible, isFalse);
    expect(outbound.projectileVisible, isTrue);
    expect(outbound.returning, isFalse);
    expect(returning.returning, isTrue);
    expect(end.projectileVisible, isFalse);
    expect(end.pose, 'idle_1');
  });

  test('M14.5-R1 Hagis-Sanga mirrors body motion', () {
    final right =
        sampleTikbalangHagisSangaPresentation(.30, facesRight: true);
    final left =
        sampleTikbalangHagisSangaPresentation(.30, facesRight: false);

    expect(right.x, closeTo(-left.x, .0001));
    expect(right.rotation, closeTo(-left.rotation, .0001));
  });

  test('M14.5-R1 combat profile contains approved third attack', () {
    final profile = File(
      'lib/data/prototype_combat_profiles.dart',
    ).readAsStringSync();
    final normalized = compact(profile);

    expect(normalized, contains("id:'tikbalang_branch_throw'"));
    expect(normalized, contains("name:'Hagis-Sanga'"));
    expect(normalized, contains('range:AttackRange.range2'));
    expect(normalized, contains('damage:20'));
  });

  test('M14.5-R1 renderer maps branch throw to special production state', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    final normalized = compact(source);

    expect(
      normalized,
      contains("widget.attackId=='tikbalang_branch_throw'"),
    );
    expect(normalized, contains('TikbalangAnimationState.special'));
    expect(source, contains('sampleTikbalangHagisSangaPresentation('));
    expect(source, contains('tikbalangHagisSangaEffectKey'));
  });

  test('M14.5-R1 preserves Sipa and Ikot-Ikot contracts', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    final normalized = compact(source);

    expect(normalized, contains("widget.attackId=='tikbalang_wild_kick'"));
    expect(normalized, contains("widget.attackId=='tikbalang_lost_trail'"));
  });
}
