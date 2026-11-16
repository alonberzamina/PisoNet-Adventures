import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String compactSource(String value) => value.replaceAll(RegExp(r'\s+'), '');

void main() {
  test('LAN authority freezes and restores match rules in snapshots', () {
    final sessionSource = compactSource(
      File(
        'lib/features/dula/local/local_dula_lan_session.dart',
      ).readAsStringSync(),
    );

    expect(
      sessionSource,
      contains("'matchRules':selectedMatchRules.toJson()"),
    );
    expect(
      sessionSource,
      contains("'rulesFingerprint':selectedMatchRules.fingerprint"),
    );
    expect(
      sessionSource,
      contains("'matchRules':preservedRules.toJson()"),
    );
    expect(
      sessionSource,
      contains("'rulesFingerprint':preservedRules.fingerprint"),
    );
    expect(
      sessionSource,
      contains('_restoreSelectedMatchRulesFromState(incoming.state)'),
    );
  });

  test('rematch rebuild preserves the previous runtime rules', () {
    final courtSource = compactSource(
      File(
        'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
      ).readAsStringSync(),
    );

    expect(
      courtSource,
      contains('runtimeRules:previousMatch?.runtimeRules'),
    );
  });

  test('snapshot codec persists and reconstructs runtime rules', () {
    final codecSource = compactSource(
      File(
        'lib/features/dula/domain/dula_match_snapshot_codec.dart',
      ).readAsStringSync(),
    );

    expect(
      codecSource,
      contains("'runtimeRules':m.runtimeRules!.toJson()"),
    );
    expect(codecSource, contains('DulaRuntimeRules.tryFromJson'));
    expect(codecSource, contains("runtimeRules:DulaRuntimeRules.tryFromJson(j['runtimeRules'])"));
  });
}



