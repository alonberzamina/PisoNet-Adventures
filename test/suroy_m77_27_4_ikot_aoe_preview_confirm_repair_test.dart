import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SUROY M77.27.4 Ikot-Ikot AOE preview/confirm repair', () {
    late String source;

    setUpAll(() {
      source = File(
        'lib/features/suroy/pixel_parity/presentation/dula_court_presentation_parity.dart',
      ).readAsStringSync();
    });

    test('Ikot-Ikot is a Suroy pixel-court hex-target attack', () {
      expect(source, contains("attackId == 'tikbalang_lost_trail'"));
    });

    test('first tap stores preview instead of immediately committing', () {
      expect(source, contains('int? _pendingHexAttackPreview;'));
      expect(source, contains("if (pending.id == 'tikbalang_lost_trail')"));
      expect(source, contains('if (_pendingHexAttackPreview != hex)'));
      expect(source, contains('_pendingHexAttackPreview = hex;'));
      expect(source, contains('tap the center hex again to confirm'));
    });

    test('preview uses full Dula seven-hex footprint', () {
      expect(source, contains('affected.length != 7'));
      expect(source, contains('HexEngagementRules.affectedHexes('));
      expect(source, contains('aoeAffectedZones: _previewAoeAffectedHexes'));
      expect(source, contains("aoePrimaryZone: _pendingAttack?.id == 'tikbalang_lost_trail'"));
    });

    test('legal Ikot centers require complete six-neighbor footprint', () {
      expect(source, contains('Set<int> get _legalAoePrimaryHexes'));
      expect(source, contains("attack.id != 'tikbalang_lost_trail'"));
      expect(source, contains('.length ==\n                7'));
    });

    test('preview clears when attack commits or mode closes', () {
      final resets = RegExp(r'_pendingHexAttackPreview = null;').allMatches(source).length;
      expect(resets, greaterThanOrEqualTo(3));
    });
  });
}
