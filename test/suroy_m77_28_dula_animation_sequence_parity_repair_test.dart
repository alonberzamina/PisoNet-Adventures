import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SUROY M77.28 Dula animation sequence parity repair', () {
    final suroyArt = File(
      'lib/features/suroy/pixel_parity/presentation/being_battle_art.dart',
    );
    final suroyCourt = File(
      'lib/features/suroy/pixel_parity/presentation/dula_court_presentation_parity.dart',
    );

    test('attack presentation is never replayed merely because a figure mounts', () {
      final source = suroyArt.readAsStringSync();
      expect(source.contains('_attackOnMountPending'), isFalse);
      expect(
        source.contains('widget.attackPulse>0 &&\n        widget.attackId!=null'),
        isFalse,
      );
    });

    test('MOVE does not directly stop or reset the ATTACK controller', () {
      final source = suroyArt.readAsStringSync();
      final moveStart = source.indexOf(
        'if(widget.movePulse!=oldWidget.movePulse && widget.movePulse>0)',
      );
      expect(moveStart, greaterThanOrEqualTo(0));
      final moveEnd = source.indexOf(
        'if(widget.defeated && !oldWidget.defeated)',
        moveStart,
      );
      expect(moveEnd, greaterThan(moveStart));
      final moveBlock = source.substring(moveStart, moveEnd);
      expect(moveBlock.contains('_attackController.stop()'), isFalse);
      expect(moveBlock.contains('_attackController.reset()'), isFalse);
    });

    test('Suroy court blocks ATTACK while Dula-style move visual is active', () {
      final source = suroyCourt.readAsStringSync();
      expect(
        source.contains(
          'bool _canRequestAttack(String instanceId) =>\n'
          '      !_paused &&\n'
          '      !_attackRequestPending &&\n'
          '      _moves.isEmpty',
        ),
        isTrue,
      );
    });

    test('Tikbalang attack state is resolved before normal movement state like Dula', () {
      final source = suroyArt.readAsStringSync();
      final start = source.indexOf('final tikbalangState = widget.defeated');
      expect(start, greaterThanOrEqualTo(0));
      final end = source.indexOf('final tikbalangProgress = switch', start);
      expect(end, greaterThan(start));
      final block = source.substring(start, end);
      expect(
        block.indexOf("widget.attackId == 'tikbalang_wild_kick'"),
        lessThan(block.indexOf('TikbalangAnimationState.move')),
      );
    });
  });
}
