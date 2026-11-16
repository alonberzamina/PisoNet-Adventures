import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('B2.67.1 preserves established biome case ordering',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    final biringanStart=source.indexOf('if(isBiringan){');
    final clearing=source.indexOf('case _BiomeKind.clearing:',biringanStart);
    final coast=source.indexOf('case _BiomeKind.coast:',clearing);
    final water=source.indexOf('case _BiomeKind.water:',coast);
    expect(biringanStart,greaterThanOrEqualTo(0));
    expect(clearing,greaterThan(biringanStart));
    expect(coast,greaterThan(clearing));
    expect(water,greaterThan(coast));
  });
}

