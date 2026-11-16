import 'suroy_court_3x10_foundation.dart';

/// Suroy-only exact-hex coordinate helpers.
///
/// This deliberately owns no Dula imports or Dula gameplay rules.
abstract final class SuroyHexRules {
  static const int rowCount = SuroyCourt3x10Foundation.rowCount;
  static const int columnCount = SuroyCourt3x10Foundation.columnCount;
  static const int hexCount = SuroyCourt3x10Foundation.hexCount;

  static bool isValidHex(int hex) =>
      SuroyCourt3x10Foundation.isValidHex(hex);

  static (int row, int column) coordinates(int globalHex) =>
      SuroyCourt3x10Foundation.coordinates(globalHex);

  static int globalHexAt(int row, int column) =>
      SuroyCourt3x10Foundation.globalHexAt(row, column);

  static Set<int> adjacentHexes(int globalHex) =>
      SuroyCourt3x10Foundation.adjacentHexes(globalHex);

  /// Suroy-owned copy of the frozen Dula exact-hex distance contract.
  /// Uses the same legacy 3x10 Court coordinate mapping as adjacentHexes().
  static int distance(int from, int to) {
    if (!isValidHex(from) || !isValidHex(to)) return 999;
    final a = coordinates(from);
    final b = coordinates(to);
    final aq = a.$2 - ((a.$1 - (a.$1 & 1)) ~/ 2);
    final bq = b.$2 - ((b.$1 - (b.$1 & 1)) ~/ 2);
    final ax = aq, az = a.$1, ay = -ax - az;
    final bx = bq, bz = b.$1, by = -bx - bz;
    return ((ax - bx).abs() + (ay - by).abs() + (az - bz).abs()) ~/ 2;
  }

  static int displayNumber(int globalHex) {
    final point = coordinates(globalHex);
    return point.$1 * columnCount + point.$2 + 1;
  }
}
