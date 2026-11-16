import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

String compact(String value) => value.replaceAll(RegExp(r'\s+'), '');

void main() {
  test('R4 compatibility follows dedicated Tikbalang image routing', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    final normalized = compact(source);

    expect(source, contains('tikbalangFrameAsset'));
    expect(
      normalized.contains(
        'tikbalangDedicatedRenderActive?Image.asset(tikbalangFrameAsset',
      ),
      isTrue,
    );
    expect(
      normalized.contains(
        'ValueKey<String>(tikbalangFrameAsset)',
      ),
      isTrue,
    );
  });

  test('R4 compatibility keeps base-state motion gating', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    final normalized = compact(source);

    for (final field in <String>[
      'x',
      'y',
      'rotation',
      'scaleX',
      'scaleY',
    ]) {
      expect(
        normalized.contains(
          'tikbalangProductionFrameActive?tikbalangMotion.$field',
        ),
        isTrue,
        reason: 'Missing Tikbalang production motion gate: $field',
      );
    }
  });

  test('R4 compatibility preserves Manananggal flicker-free contract', () {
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
