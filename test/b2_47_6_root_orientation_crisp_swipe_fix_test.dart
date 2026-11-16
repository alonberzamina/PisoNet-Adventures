import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('B2.47.6 classifies tablet from full physical display and explicitly allows all rotations', () {
    final policy = File('lib/app/orientation_policy.dart').readAsStringSync();
    final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(policy, contains('final display = view.display'));
    expect(policy, contains('display.size / dpr'));
    expect(policy, contains('logicalDisplay.shortestSide >= 600'));
    expect(policy, contains('DeviceOrientation.portraitUp'));
    expect(policy, contains('DeviceOrientation.landscapeLeft'));
    expect(policy, contains('DeviceOrientation.landscapeRight'));
    expect(manifest, isNot(contains('android:screenOrientation')));
  });

  test('B2.47.6 uses threshold swipe instead of free-follow drag', () {
    final source = File('lib/features/home/presentation/play_screen.dart').readAsStringSync();
    expect(source, contains('double _traySwipeDistanceX = 0'));
    expect(source, contains('distance.abs() >= 24'));
    expect(source, contains('velocity.abs() >= 220'));
    expect(source, contains('_carouselPage + direction'));
    expect(source, isNot(contains('_trayDragOffsetX')));
    expect(source, isNot(contains('Matrix4.translationValues')));
  });
}
