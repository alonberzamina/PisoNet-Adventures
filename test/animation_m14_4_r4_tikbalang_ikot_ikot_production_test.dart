import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/tikbalang_ikot_ikot_presentation.dart';

String compact(String value) => value.replaceAll(RegExp(r'\s+'), '');

void main() {
  test('M14.4-R4 Ikot-Ikot has windup spin effect and recovery', () {
    final windup =
        sampleTikbalangIkotIkotPresentation(.12, facesRight: true);
    final active =
        sampleTikbalangIkotIkotPresentation(.50, facesRight: true);
    final recovery =
        sampleTikbalangIkotIkotPresentation(.90, facesRight: true);

    expect(windup.pose, 'alert');
    expect(active.pose, anyOf('move_1', 'move_2', 'move_3'));
    expect(active.effectOpacity, greaterThan(0));
    expect(recovery.effectOpacity, 0);
  });

  test('M14.4-R4 Ikot-Ikot mirrors horizontal motion by owner', () {
    final right =
        sampleTikbalangIkotIkotPresentation(.48, facesRight: true);
    final left =
        sampleTikbalangIkotIkotPresentation(.48, facesRight: false);

    expect(right.x, closeTo(-left.x, .0001));
    expect(right.rotation, closeTo(-left.rotation, .0001));
    expect(right.effectSpin, closeTo(-left.effectSpin, .0001));
  });

  test('renderer maps lost trail to Tikbalang attack2', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    final normalized = compact(source);

    expect(
      normalized,
      contains("widget.attackId=='tikbalang_lost_trail'"),
    );
    expect(normalized, contains('TikbalangAnimationState.attack2'));
    expect(source, contains('sampleTikbalangIkotIkotPresentation('));
  });

  test('M14.4-R4 preserves approved Sipa wiring', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    final normalized = compact(source);

    expect(
      normalized,
      contains("widget.attackId=='tikbalang_wild_kick'"),
    );
    expect(source, contains('sampleTikbalangSipaPresentation('));
  });

  test('M14.4-R4 preserves Ikot-Ikot semantic combat contract', () {
    final profile = File(
      'lib/data/prototype_combat_profiles.dart',
    ).readAsStringSync();
    final normalized = compact(profile);

    expect(normalized, contains("id:'tikbalang_lost_trail'"));
    expect(normalized, contains("name:'Ikot-Ikot'"));
    expect(normalized, contains('damage:0'));
    expect(normalized, contains('range:AttackRange.range1'));

    final rosterLock = File(
      'test/combat_m27_personalized_roster_integration_lock_test.dart',
    ).readAsStringSync();
    final rosterNormalized = compact(rosterLock);

    expect(
      rosterNormalized,
      contains(
        "('tikbalang_lost_trail','Ikot-Ikot',0,"
        "AttackRange.range1,AreaPattern.zone)",
      ),
    );
  });

  test('M14.4-R4 Ikot effect is a Stack sibling before selected marker', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    final effectIf = source.indexOf(
      'if (tikbalangIkotIkotPresentation != null &&',
    );
    final effectKey = source.indexOf('key: tikbalangIkotIkotEffectKey');
    final selected = source.indexOf('if (widget.selected)');

    expect(effectIf, greaterThanOrEqualTo(0));
    expect(effectKey, greaterThan(effectIf));
    expect(selected, greaterThan(effectKey));
  });
}
