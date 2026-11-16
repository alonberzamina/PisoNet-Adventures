
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M16.2 foundation remains present after M16.3-R3', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('aswangProductionImageKey'));
    expect(source, contains('aswangBalatKayoImageKey'));
    expect(source, contains('aswangFallbackFrameAsset'));
    expect(source, contains('_precacheAswangFrames'));
    expect(source, contains('aswangBasePresentation'));
    expect(source, contains('AswangAnimationState.move=>aswangBasePresentation?.frameIndex??2'));
  });

  test('M16.2 later-state contracts remain preserved', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('AswangAnimationState.kalmot=>'));
    expect(source, contains('AswangAnimationState.tikTik=>'));
    expect(source, contains('AswangAnimationState.hit=>7'));
    expect(source, contains('AswangAnimationState.defeat=>8'));
    expect(source, contains('widget.balatKayoActive'));
  });
}
