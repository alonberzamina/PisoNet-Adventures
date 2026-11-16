import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/being_battle_art.dart';

void main(){
  test('AF-M2.3.1 enlarges only the approved right-facing frame occupancy',(){
    expect(tiyanakRightFrameOccupancyScale,1.28);
    expect(tiyanakRightFramePivotAlignment.x,0);
    expect(tiyanakRightFramePivotAlignment.y,.792);
  });
}
