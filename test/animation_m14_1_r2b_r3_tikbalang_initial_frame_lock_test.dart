import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

String compact(String value) => value.replaceAll(RegExp(r'\s+'), '');

void main() {
  test('R2B-R3 Tikbalang owns image rendering for every state', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    final normalized = compact(source);

    expect(
      normalized.contains('finaltikbalangDedicatedRenderActive=isTikbalang;'),
      isTrue,
    );
    expect(
      normalized.contains(
        'tikbalangDedicatedRenderActive?Image.asset(tikbalangFrameAsset',
      ),
      isTrue,
    );
  });

  test('R2B-R3 initial and summon frame are production atlas based', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    final normalized = compact(source);

    expect(
      normalized.contains("TikbalangAnimationState.summon=>'idle_1'"),
      isTrue,
    );
    expect(source, contains('tikbalangFallbackAsset'));
    expect(
      source,
      contains("'tikbalang_\${tikbalangFrameDirection}_idle_1.png'"),
    );
  });

  test('R2B-R3 production motion remains only on base states', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    final normalized = compact(source);

    for (final field in <String>['x', 'y', 'rotation', 'scaleX', 'scaleY']) {
      expect(
        normalized.contains(
          'tikbalangProductionFrameActive?tikbalangMotion.$field',
        ),
        isTrue,
      );
      expect(
        normalized.contains(
          'tikbalangDedicatedRenderActive?tikbalangMotion.$field',
        ),
        isFalse,
      );
    }
  });

  test('R2B-R3 preserves Manananggal flicker-free contract', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(
      source,
      isNot(contains('ValueKey<String>(manananggalUpperFrameAsset)')),
    );
    expect(source, contains('manananggalMovePoseKey'));
  });
}
