import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('B2.41.1 wires Court-level Being action overlay callbacks', () {
    final court = File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();

    expect(court, contains('required this.actionRingBeingInstanceId'));
    expect(court, contains('required this.onBeingMove'));
    expect(court, contains('required this.onBeingAttack'));
    expect(court, contains('required this.onBeingDetails'));
    expect(court, contains('required this.onBeingRingClose'));
    expect(court, contains('required this.onAttackChosen'));

    expect(court, contains('final String? actionRingBeingInstanceId;'));
    expect(court, contains('final VoidCallback onBeingMove;'));
    expect(court, contains('final VoidCallback onBeingAttack;'));
    expect(court, contains('final VoidCallback onBeingDetails;'));
    expect(court, contains('final VoidCallback onBeingRingClose;'));
    expect(court, contains('final ValueChanged<BeingAttack> onAttackChosen;'));

    expect(court, contains('onMove:onBeingMove'));
    expect(court, contains('onAttack:onBeingAttack'));
    expect(court, contains('onDetails:onBeingDetails'));
    expect(court, contains('onChoose:onAttackChosen'));
  });
}
