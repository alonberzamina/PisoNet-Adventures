import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/tikbalang_hit_presentation.dart';

String compact(String value) => value.replaceAll(RegExp(r'\s+'), '');

void main() {
  test('M14.6 Tikbalang hit recoils and recovers', () {
    final early = sampleTikbalangHitPresentation(.10, facesRight: true);
    final middle = sampleTikbalangHitPresentation(.36, facesRight: true);
    final end = sampleTikbalangHitPresentation(.90, facesRight: true);

    expect(early.flashOpacity, greaterThan(0));
    expect(early.x, lessThan(0));
    expect(middle.x.abs(), greaterThan(0));
    expect(end.x, 0);
    expect(end.pose, 'idle_1');
  });

  test('M14.6 hit mirrors horizontally for both owners', () {
    final right = sampleTikbalangHitPresentation(.18, facesRight: true);
    final left = sampleTikbalangHitPresentation(.18, facesRight: false);

    expect(right.x, closeTo(-left.x, .0001));
    expect(right.rotation, closeTo(-left.rotation, .0001));
  });

  test('renderer uses Tikbalang hit production presentation', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    final normalized = compact(source);

    expect(normalized, contains('TikbalangAnimationState.hit'));
    expect(source, contains('sampleTikbalangHitPresentation('));
    expect(source, contains('tikbalangHitEffectKey'));
  });

  test('M14.6 preserves Sipa and Ikot-Ikot routing', () {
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
  });

  test('M14.5 reserved special remains unwired to a gameplay attack ID', () {
    final profile = File(
      'lib/data/prototype_combat_profiles.dart',
    ).readAsStringSync();
    final normalized = compact(profile);

    expect(normalized, contains("id:'tikbalang_wild_kick'"));
    expect(normalized, contains("id:'tikbalang_lost_trail'"));
  });
}
