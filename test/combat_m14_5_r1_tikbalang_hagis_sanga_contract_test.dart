
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

String compact(String value) => value.replaceAll(RegExp(r'\s+'), '');

void main() {
  test('M14.5-R1 combat source contains approved Hagis-Sanga contract', () {
    final source = File(
      'lib/data/prototype_combat_profiles.dart',
    ).readAsStringSync();
    final normalized = compact(source);

    expect(normalized, contains("id:'tikbalang_branch_throw'"));
    expect(normalized, contains("name:'Hagis-Sanga'"));
    expect(normalized, contains('range:AttackRange.range2'));
    expect(normalized, contains('damage:20'));
  });

  test('M14.5-R1 keeps Tikbalang attack order stable', () {
    final source = File(
      'lib/data/prototype_combat_profiles.dart',
    ).readAsStringSync();

    final sipa = source.indexOf("id: 'tikbalang_wild_kick'");
    final ikot = source.indexOf("id: 'tikbalang_lost_trail'");
    final hagis = source.indexOf("id: 'tikbalang_branch_throw'");

    expect(sipa, greaterThanOrEqualTo(0));
    expect(ikot, greaterThan(sipa));
    expect(hagis, greaterThan(ikot));
  });

  test('personalized roster lock defines Hagis-Sanga as Range2 single', () {
    final lock = File(
      'test/combat_m27_personalized_roster_integration_lock_test.dart',
    ).readAsStringSync();
    final normalized = compact(lock);

    expect(
      normalized,
      contains(
        "('tikbalang_branch_throw','Hagis-Sanga',20,"
        "AttackRange.range2,AreaPattern.single)",
      ),
    );
  });
}
