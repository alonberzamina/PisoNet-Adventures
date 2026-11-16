
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M16.3-R6 Aswang Move stays active for whole court travel', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    final compact = source.replaceAll(RegExp(r'\s+'), '');

    expect(
      compact,
      contains(
        ':movePresentationActive'
        '?AswangAnimationState.move',
      ),
    );
  });

  test('M16.3-R6 Move progress continues after controller pulse', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    final compact = source.replaceAll(RegExp(r'\s+'), '');

    expect(
      compact,
      contains(
        'AswangAnimationState.move=>'
        '_moveController.isAnimating'
        '?_moveController.value'
        ':_idleController.value',
      ),
    );
  });

  test('M16.3-R6 preserves strong existing-asset presentation', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('aswangBasePresentation'));
    expect(source, contains('aswangProductionImageKey'));
    expect(source, contains('aswangBalatKayoImageKey'));
    expect(source, contains('gaplessPlayback:true'));
  });

  test('M16.3-R6 preserves Kalmot Tik-Tik and later states', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('AswangAnimationState.kalmot=>'));
    expect(source, contains('AswangAnimationState.tikTik=>'));
    expect(source, contains('AswangAnimationState.hit=>7'));
    expect(source, contains('AswangAnimationState.defeat=>8'));
    expect(source, contains('AswangAnimationState.victory=>1'));
  });

  test('M16.3-R6 uses no replacement Aswang PNG assets', () {
    expect(
      Directory('assets/beings/aswang_production_atlas').existsSync(),
      isFalse,
    );
  });
}
