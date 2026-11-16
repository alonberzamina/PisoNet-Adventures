import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/being_battle_art.dart';

void main() {
  test('Tiyanak atlas preserves the approved small-child Court proportion', () {
    expect(tiyanakCourtProportionCorrection, .78);
    expect(
      tiyanakRightFrameOccupancyScale * tiyanakCourtProportionCorrection,
      closeTo(1, .002),
    );
    expect(
      tiyanakLeftFrameOccupancyScale * tiyanakCourtProportionCorrection,
      closeTo(1, .002),
    );
  });
}
