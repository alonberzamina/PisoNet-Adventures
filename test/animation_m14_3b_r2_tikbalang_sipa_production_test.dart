import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/tikbalang_sipa_presentation.dart';

String compact(String value) => value.replaceAll(RegExp(r'\s+'), '');

void main() {
  test('M14.3B-R2 Sipa has anticipation impact and recovery', () {
    final windup =
        sampleTikbalangSipaPresentation(.12, facesRight: true);
    final impact =
        sampleTikbalangSipaPresentation(.53, facesRight: true);
    final recovery =
        sampleTikbalangSipaPresentation(.86, facesRight: true);

    expect(windup.pose, 'alert');
    expect(impact.pose, anyOf('move_1', 'move_3'));
    expect(impact.x.abs(), greaterThan(windup.x.abs()));
    expect(recovery.x.abs(), lessThan(impact.x.abs()));
  });

  test('M14.3B-R2 Sipa mirrors by owner direction', () {
    final right =
        sampleTikbalangSipaPresentation(.50, facesRight: true);
    final left =
        sampleTikbalangSipaPresentation(.50, facesRight: false);

    expect(right.x, closeTo(-left.x, .0001));
    expect(right.rotation, closeTo(-left.rotation, .0001));
  });

  test('renderer declares Sipa presentation before frame-name use', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    final declaration = source.indexOf('final tikbalangSipaPresentation =');
    final frameName = source.indexOf('final tikbalangFrameName =');

    expect(declaration, greaterThanOrEqualTo(0));
    expect(frameName, greaterThan(declaration));
  });

  test('renderer maps only Wild Kick to Tikbalang attack1', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    final normalized = compact(source);

    expect(
      normalized,
      contains("widget.attackId=='tikbalang_wild_kick'"),
    );
    expect(normalized, contains('TikbalangAnimationState.attack1'));
    expect(source, contains('sampleTikbalangSipaPresentation('));
    expect(source, isNot(contains('tikbalangSipaPresentation!')));
  });

  test('M14.3B-R2 preserves Sipa combat contract', () {
    final profile = File(
      'lib/data/prototype_combat_profiles.dart',
    ).readAsStringSync();
    final normalized = compact(profile);

    expect(
      normalized,
      contains("id:'tikbalang_wild_kick',name:'Sipa'"),
    );
    expect(normalized, contains('damage:28'));
    expect(normalized, contains('range:AttackRange.melee'));
  });
}
