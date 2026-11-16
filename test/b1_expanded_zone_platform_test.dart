import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/b1_forest_terrain_prototype_screen.dart';

void main() {
  testWidgets('B2.16.1 preserves shared mesh while expanding zone platform',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: B1ForestTerrainPrototypeScreen(),
      ),
    );

    expect(
      find.byKey(const ValueKey('b1-shared-vertex-mesh')),
      findsNWidgets(5),
    );

    for (var i = 0; i < 6; i++) {
      expect(
        find.byKey(ValueKey('b1-forest-hex-$i')),
        findsNWidgets(5),
      );
    }

    expect(tester.takeException(), isNull);
  });
}
