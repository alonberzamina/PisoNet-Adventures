import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

String compact(String value) => value.replaceAll(RegExp(r'\s+'), '');

void main() {
  test('R5 compatibility keeps Tikbalang visible with production fallback', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    final normalized = compact(source);

    expect(source, contains('sampleTikbalangMotion('));
    expect(source, isNot(contains('sampleTikbalangBaseMotion(')));
    expect(source, contains('tikbalangFallbackAsset'));
    expect(
      normalized.contains(
        'tikbalangDedicatedRenderActive?Image.asset(tikbalangFrameAsset',
      ),
      isTrue,
    );
  });

  test('R5 compatibility uses frame-specific Tikbalang key', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    final normalized = compact(source);

    expect(
      normalized.contains('ValueKey<String>(tikbalangFrameAsset)'),
      isTrue,
    );
  });

  test('R5 compatibility preserves Manananggal flicker policy', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(
      source,
      isNot(contains('ValueKey<String>(manananggalUpperFrameAsset)')),
    );
  });
}
