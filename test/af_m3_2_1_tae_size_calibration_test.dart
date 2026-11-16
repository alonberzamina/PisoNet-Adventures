import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/being_battle_art.dart';

void main(){
  test('AF-M3.2.1 normalizes Tae Throw occupancy per direction',(){
    expect(tiyanakTaeRightFrameOccupancyScale,.93);
    expect(tiyanakTaeLeftFrameOccupancyScale,1.13);
    expect(tiyanakTaeRightFrameOccupancyScale,lessThan(tiyanakRightFrameOccupancyScale));
    expect(tiyanakTaeLeftFrameOccupancyScale,lessThan(tiyanakLeftFrameOccupancyScale));
  });
}
