import 'court16_davao_hex_matrix.dart';
import 'court_definition.dart';
import 'hex_engagement_rules.dart';
import 'pisonet_court_services.dart';

/// Court 16 registration contract.
///
/// This M2A layer deliberately does not mutate BibayCourtManifest yet.
/// It establishes a typed, testable contract between:
/// - Court 15 as the exact-hex gameplay foundation,
/// - Court 16's approved Davao 30-hex matrix, and
/// - the preserved legacy Davao Court.
///
/// M2B can then add Court 16 to the live manifest using the audited current
/// registry constructor/signature without guessing or replacing legacy Davao.
abstract final class Court16DavaoRegistration {
  static const String id = Court16DavaoHexMatrix.courtId;
  static const String displayName = Court16DavaoHexMatrix.displayName;

  /// Canonical exact-hex foundation. This must continue to resolve to Court 15.
  static String get foundationCourtId => HexEngagementRules.courtId;

  static CourtDefinition get foundationCourt =>
      BibayCourtManifest.byId(foundationCourtId);

  /// Preserve the existing legacy Davao Court as a separate reference until
  /// migration is explicitly approved.
  static CourtDefinition get legacyDavaoCourt =>
      BibayCourtManifest.davaoCourt02;

  static bool get foundationUsesExactHex => foundationCourt.usesHexEngagement;

  static bool get legacyDavaoPreserved =>
      legacyDavaoCourt.id != id && legacyDavaoCourt.id != foundationCourtId;

  static int get exactHexCount => Court16DavaoHexMatrix.hexes.length;
}
