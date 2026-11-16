import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('B2.47 keeps phone locks and lets tablets follow physical orientation', () {
    final mainSource = File('lib/main.dart').readAsStringSync();
    final homeSource = File('lib/features/home/presentation/home_screen.dart').readAsStringSync();
    final policy = File('lib/app/orientation_policy.dart').readAsStringSync();
    final newCourt = File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    final legacyCourt = File('lib/features/dula/presentation/dula_court_screen.dart').readAsStringSync();

    expect(mainSource, contains('OrientationPolicy.clearForBootstrap()'));
    expect(mainSource, isNot(contains('OrientationPolicy.applyMenuPolicy()')));
    expect(homeSource, contains('addPostFrameCallback'));
    expect(homeSource, contains('OrientationPolicy.applyMenuPolicy()'));
    expect(policy, contains('logicalDisplay.shortestSide >= 600'));
    expect(policy, contains('isTablet'));
    expect(policy, contains('unrestricted'));
    expect(policy, contains('setPreferredOrientations(unrestricted)'));
    expect(policy, contains('DeviceOrientation.portraitUp'));
    expect(policy, contains('DeviceOrientation.portraitDown'));
    expect(policy, contains('DeviceOrientation.landscapeLeft'));
    expect(policy, contains('DeviceOrientation.landscapeRight'));
    expect(newCourt, contains('OrientationPolicy.applyCourtPolicy()'));
    expect(newCourt, contains('OrientationPolicy.applyMenuPolicy()'));
    expect(legacyCourt, contains('OrientationPolicy.applyCourtPolicy()'));
    expect(legacyCourt, contains('OrientationPolicy.applyMenuPolicy()'));
  });
}
