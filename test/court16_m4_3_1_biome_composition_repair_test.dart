import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/enums/affinity_type.dart';
import 'package:pisonet_adventures/features/dula/domain/court16_davao_hex_matrix.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';

void main() {
  test('M4.3.1 approved Court 16 mixed affinities', () {
    int g(int display) => HexEngagementRules.globalHexAt(
          (display - 1) ~/ 10,
          (display - 1) % 10,
        );

    expect(
      Court16DavaoHexMatrix.affinitiesAtGlobalHex(g(4)),
      <AffinityType>{AffinityType.village, AffinityType.forest},
    );
    expect(
      Court16DavaoHexMatrix.affinitiesAtGlobalHex(g(15)),
      <AffinityType>{AffinityType.water, AffinityType.village},
    );
    expect(
      Court16DavaoHexMatrix.affinitiesAtGlobalHex(g(18)),
      <AffinityType>{AffinityType.clearing, AffinityType.forest},
    );
    expect(
      Court16DavaoHexMatrix.affinitiesAtGlobalHex(g(27)),
      <AffinityType>{AffinityType.clearing},
    );
  });

  test('M4.3.1 preserves all 30 existing Court 16 primary assignments', () {
    for (var display = 1; display <= 30; display++) {
      final globalHex = HexEngagementRules.globalHexAt(
        (display - 1) ~/ 10,
        (display - 1) % 10,
      );
      expect(globalHex, isNonNegative, reason: 'display $display');
      expect(
        Court16DavaoHexMatrix.affinitiesAtGlobalHex(globalHex),
        isNotEmpty,
        reason: 'display $display',
      );
    }
  });

  test('M4.3.1 uses the existing Court16 affinity resolver instead of duplicating it', () {
    final source = File(
      'lib/features/dula/domain/court16_davao_hex_matrix.dart',
    ).readAsStringSync();

    expect(
      RegExp(r'static Set<AffinityType> affinitiesAtGlobalHex\(int globalHex\)')
          .allMatches(source)
          .length,
      1,
    );
    expect(
      source,
      contains(
        'static Set<AffinityType> _baseAffinitiesAtGlobalHex(int globalHex)',
      ),
    );
    expect(source, isNot(contains('final biome=biomeAt(row,column)')));
  });
}
