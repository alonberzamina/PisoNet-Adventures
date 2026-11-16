import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

String compact(String value) => value.replaceAll(RegExp(r'\s+'), '');

void main() {
  test('R12 compatibility retains changing Tikbalang frame key', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    final normalized = compact(source);

    expect(
      normalized.contains('ValueKey<String>(tikbalangFrameAsset)'),
      isTrue,
    );
  });

  test('R12 compatibility keeps dedicated image routing', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    final normalized = compact(source);

    expect(
      normalized.contains(
        'tikbalangDedicatedRenderActive?Image.asset(tikbalangFrameAsset',
      ),
      isTrue,
    );
  });

  test('R12 compatibility keeps base-state transform motion', () {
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
    }
  });
}
