import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/enums/affinity_type.dart';
import 'package:pisonet_adventures/features/dula/domain/court17_biringan_hex_matrix.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_snapshot_codec.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';
import 'package:pisonet_adventures/features/dula/domain/court_exact_hex_terrain_resolver.dart';

int _globalHexForDisplay(int display) {
  final row = (display - 1) ~/ 10;
  final column = (display - 1) % 10;
  final zone = column ~/ 2;
  final local = (2 - row) * 2 + (column % 2);
  return zone * 6 + local;
}

void main() {
  final court = BibayCourtManifest.biringanHexCourt17;

  test('Court17 M7C.1 canonical Court17 identity and approved asset', () {
    expect(court.id, 'court_17_biringan');
    expect(court.usesHexEngagement, isTrue);
    expect(court.mapAsset, 'assets/courts/biringan_court_17.png');
    expect(BibayCourtManifest.byId(court.id).id, court.id);
  });

  test('Court17 M7C.1 exact-hex runtime resolver matches all 30 matrix cells', () {
    for (var globalHex = 0; globalHex < 30; globalHex++) {
      expect(
        CourtExactHexTerrainResolver.baseAffinitiesAt(
          court: court,
          globalHex: globalHex,
        ),
        Court17BiringanHexMatrix.affinitiesAtGlobalHex(globalHex),
        reason: 'global hex $globalHex',
      );
    }
  });

  test('Court17 M7C.1 approved mixed affinities survive runtime resolution', () {
    const expected = <int, Set<AffinityType>>{
      13: {AffinityType.village, AffinityType.forest},
      14: {AffinityType.forest, AffinityType.water},
      15: {AffinityType.water, AffinityType.village},
      16: {AffinityType.water, AffinityType.clearing},
      18: {AffinityType.village, AffinityType.forest},
      25: {AffinityType.village, AffinityType.forest},
      26: {AffinityType.village, AffinityType.water},
      27: {AffinityType.village, AffinityType.water},
      28: {AffinityType.village, AffinityType.forest},
    };

    for (final entry in expected.entries) {
      expect(
        CourtExactHexTerrainResolver.baseAffinitiesAt(
          court: court,
          globalHex: _globalHexForDisplay(entry.key),
        ),
        entry.value,
        reason: 'visible hex ${entry.key}',
      );
    }
  });

  test('Court17 M7C.1 unchanged Water hex preserves Water authority input', () {
    final affinities = CourtExactHexTerrainResolver.baseAffinitiesAt(
      court: court,
      globalHex: _globalHexForDisplay(17),
    );
    expect(affinities.contains(AffinityType.water), isTrue);
  });

  test('Court17 M7C.1 snapshot round-trip preserves Court17 identity', () {
    final match = DulaMatchController(courtDefinition: court);
    final encoded = DulaMatchSnapshotCodec.encode(match);
    final restored = DulaMatchSnapshotCodec.decode(encoded);
    expect(restored.courtDefinition.id, court.id);
  });

  test('Court17 M7C.1 Local Dula preserves proposal authoritative match and synced launch contracts', () {
    final source = File(
      'lib/features/dula/local/local_dula_lobby_screen.dart',
    ).readAsStringSync();

    expect(source, contains("id: 'court_17_biringan'"));
    expect(source, contains("artwork: 'assets/courts/biringan_court_17.png'"));

    expect(
      RegExp(r'session\.proposeCourt\s*\(\s*courtId\s*\)').hasMatch(source),
      isTrue,
    );
    expect(
      RegExp(
        r'final\s+courtId\s*=\s*session\.selectedCourt\s*;',
      ).hasMatch(source),
      isTrue,
    );
    expect(
      RegExp(
        r'courtDefinition\s*:\s*BibayCourtManifest\.byId\s*\(\s*courtId\s*\)',
      ).hasMatch(source),
      isTrue,
    );
    expect(
      RegExp(
        r'courtId\s*:\s*courtId',
      ).hasMatch(source),
      isTrue,
    );
    expect(source, contains('initialNetworkMatchSnapshot: matchJson'));
  });
}
