import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/court_definition.dart';

void main(){
  final source=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('B2.68 animates dedicated Biringan front accents',(){
    expect(source.contains('class _BiringanFrontAccent extends StatefulWidget'),isTrue);
    expect(source.contains('class _BiringanFrontAccentPainter'),isTrue);
    expect(source.contains('Duration(seconds:10)'),isTrue);
    expect(source.contains('final sway=math.sin(phase+i*.78)'),isTrue);
    expect(source.contains('final fade=.24+.38*'),isTrue);
  });

  test('B2.68 refines the five front identities',(){
    expect(source.contains('quadraticBezierTo(s.width*.36,s.height*.66'),isTrue);
    expect(source.contains('RRect.fromRectAndRadius(Rect.fromLTWH(x,ground-h,s.width*.15,h)'),isTrue);
    expect(source.contains('width:s.width*.94,height:s.height*.43'),isTrue);
    expect(source.contains('final phantom=Paint()'),isTrue);
    expect(source.contains('if(zoneIndex==4)art'),isTrue);
  });

  test('B2.68 preserves approved Biringan mechanics',(){
    final court=CourtRegistry.biringanCourt03;
    expect(court.zones.map((zone)=>zone.biome),[
      CourtBiome.forest,
      CourtBiome.village,
      CourtBiome.clearing,
      CourtBiome.water,
      CourtBiome.cemetery,
    ]);
    expect(court.zones.any((zone)=>zone.biome==CourtBiome.coast),isFalse);
    expect(CourtRegistry.defaultCourtId,'siquijor_01');
  });
}
