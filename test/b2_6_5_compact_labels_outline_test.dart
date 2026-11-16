import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/court_definition.dart';

void main(){
  final source=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('compact terrain labels remain present through Court 01 definition',(){
    final court=CourtRegistry.siquijorCourt01;
    expect(court.zones.map((zone)=>zone.label).toList(),
      equals(const ['HOME A','NEAR A','CENTER','NEAR B','HOME B']));
  });

  test('unified polygon hit architecture remains present',(){
    expect(source.contains('_hitGlobalHex('),isTrue);
    expect(source.contains('final localHex=mesh.hitTest(local);'),isTrue);
  });
}
