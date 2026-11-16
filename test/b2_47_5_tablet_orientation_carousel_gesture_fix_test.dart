import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('B2.101.1 keeps route-aware landscape Court lock without manifest lock',(){
    final manifest=File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    final policy=File('lib/app/orientation_policy.dart').readAsStringSync();
    expect(manifest, isNot(contains('android:screenOrientation')));
    expect(policy, contains('logicalDisplay.shortestSide >= 600'));
    expect(policy, contains('isTablet'));
    final courtPolicy=policy.substring(policy.indexOf('applyCourtPolicy'));
    expect(courtPolicy, contains('DeviceOrientation.landscapeLeft'));
    expect(courtPolicy, contains('DeviceOrientation.landscapeRight'));
    expect(courtPolicy, isNot(contains('isTablet')));
  });

  test('B2.47.5/B2.47.6 keeps the whole focused showcase swipe-capable',(){
    final source=File('lib/features/home/presentation/play_screen.dart').readAsStringSync();
    expect(source, contains('onHorizontalDragStart: _onTraySwipeStart'));
    expect(source, contains('onHorizontalDragUpdate: _onTraySwipeUpdate'));
    expect(source, contains('onHorizontalDragEnd: (details) => _onTraySwipeEnd(details, entries.length)'));
    expect(source, isNot(contains('Matrix4.translationValues(_trayDragOffsetX, 0, 0)')));
    expect(source, contains('physics: const NeverScrollableScrollPhysics()'));
    expect(source, contains('final horizontalPadding = tabletLandscape ? 28.0 : 20.0'));
  });
}
