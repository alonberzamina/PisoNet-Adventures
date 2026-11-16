import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M14.1-R1 renderer has exactly one Tikbalang motion declaration', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    final declarations = RegExp(
      r'final\s+tikbalangMotion\s*=',
    ).allMatches(source).length;

    expect(declarations, 1);
    expect(
      source,
      contains('final tikbalangMotion = sampleTikbalangMotion('),
    );
  });

  test('M14.1-R1 removes obsolete base-motion renderer symbols', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, isNot(contains('sampleTikbalangBaseMotion(')));
    expect(source, isNot(contains('tikbalangBaseState')));
    expect(source, isNot(contains('tikbalangBaseProgress')));
  });

  test('M14.1 reconstructed Tikbalang state machine remains active', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('final tikbalangState ='));
    expect(source, contains('final tikbalangProgress ='));
    expect(
      source,
      contains('tikbalangUsesProductionBaseFrame(tikbalangState)'),
    );
    expect(source, contains('tikbalangPoseName('));
  });

  test('Manananggal flicker-free contract remains intact', () {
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
