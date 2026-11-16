import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SUROY M77.27.3 Tikbalang pixel-court hex dispatch', () {
    const suroyPath =
        'lib/features/suroy/pixel_parity/presentation/dula_court_presentation_parity.dart';
    const dulaPath =
        'lib/features/dula/presentation/dula_court_presentation_parity.dart';

    late String source;
    late String dulaSource;

    setUpAll(() {
      source = File(suroyPath).readAsStringSync();
      dulaSource = File(dulaPath).readAsStringSync();
    });

    test('Ikot-Ikot is classified as a hex-target attack', () {
      final start = source.indexOf('bool _isHexTargetAttack(String attackId)');
      expect(start, isNonNegative);
      final end = source.indexOf('bool _isImmediateAttack', start);
      expect(end, greaterThan(start));
      final contract = source.substring(start, end);

      expect(contract, contains("attackId == 'tikbalang_lost_trail'"));
      expect(contract, contains("attackId == 'kapre_smoke_burst'"));
      expect(contract, contains("attackId == 'duwende_earth_ripple'"));
      expect(contract, contains("attackId == 'sirena_water_lash'"));
    });

    test('hex selection forwards the chosen hex to Suroy attack request', () {
      final start = source.indexOf('Future<void> _selectHex(int hex) async');
      expect(start, isNonNegative);
      final end = source.indexOf('void _selectBeing(', start);
      expect(end, greaterThan(start));
      final selectHex = source.substring(start, end);

      expect(selectHex, contains('_isHexTargetAttack(pending.id)'));
      expect(selectHex, contains('targetHex: hex'));
      expect(selectHex, contains('await _requestAttack('));
    });

    test('Suroy and Dula court implementations remain structurally isolated', () {
      // Both files legitimately exist. Isolation means each owns its own court
      // implementation/classes; it does NOT mean the Dula counterpart is absent.
      expect(File(suroyPath).existsSync(), isTrue);
      expect(File(dulaPath).existsSync(), isTrue);

      expect(source, contains('class SuroyPixelCourtControls'));
      expect(source, contains('class SuroyPixelCourt'));
      expect(source, isNot(contains('class DulaParityCourtControls')));

      expect(dulaSource, contains('class DulaParityCourtControls'));
      expect(dulaSource, isNot(contains('class SuroyPixelCourtControls')));
    });
  });
}
