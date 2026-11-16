import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/b1_forest_terrain_prototype_screen.dart';

void main() {
  testWidgets('B2.16.1 connected court renders five six-hex zone meshes', (tester) async {
    await tester.pumpWidget(const MaterialApp(home:B1ForestTerrainPrototypeScreen()));
    // B2.60.1: the Living Court intentionally runs continuous environmental
    // and affinity animations, so pumpAndSettle() can never reach an idle frame.
    // Pump a bounded startup window, then assert the structural court contract.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byKey(const ValueKey('b1-shared-vertex-mesh')), findsNWidgets(5));
    for (var i=0;i<6;i++) {
      expect(find.byKey(ValueKey('b1-forest-hex-$i')), findsNWidgets(5));
    }
  });
}
