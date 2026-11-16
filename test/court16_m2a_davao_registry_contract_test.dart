import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/court16_davao_hex_matrix.dart';
import 'package:pisonet_adventures/features/dula/domain/court16_davao_registration.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

void main() {
  test('Court 16 M2A reserves a distinct Davao Court 16 identity', () {
    expect(Court16DavaoRegistration.id, 'court_16_davao_region');
    expect(Court16DavaoRegistration.displayName, contains('DAVAO REGION'));
    expect(Court16DavaoRegistration.exactHexCount, 30);
  });

  test('Court 16 M2A explicitly inherits the Court 15 exact-hex foundation', () {
    expect(
      Court16DavaoRegistration.foundationCourtId,
      HexEngagementRules.courtId,
    );
    expect(Court16DavaoRegistration.foundationUsesExactHex, isTrue);
    expect(
      Court16DavaoRegistration.foundationCourt.id,
      BibayCourtManifest.byId(HexEngagementRules.courtId).id,
    );
  });

  test('Court 16 M2A preserves legacy Davao as a separate Court reference', () {
    expect(Court16DavaoRegistration.legacyDavaoPreserved, isTrue);
    expect(
      Court16DavaoRegistration.legacyDavaoCourt.id,
      BibayCourtManifest.davaoCourt02.id,
    );
    expect(
      Court16DavaoRegistration.legacyDavaoCourt.id,
      isNot(Court16DavaoHexMatrix.courtId),
    );
  });

  test('Court 16 M2A keeps the approved M1 scattered matrix intact', () {
    expect(Court16DavaoHexMatrix.hexes, hasLength(30));
    for (final biome in Court16DavaoBiome.values) {
      expect(Court16DavaoHexMatrix.hexesForBiome(biome), hasLength(6));
    }
  });
}
