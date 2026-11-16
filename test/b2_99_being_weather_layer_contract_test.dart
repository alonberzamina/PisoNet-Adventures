import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main(){
  test('B2.99 weather paints below connected Zones and their Beings',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    final court=source
        .split('// B2.99: atmospheric weather belongs to the Court world').last
        .split('// Action and attack rings are Court-level overlays').first;
    final weather=court.indexOf('_B259CourtEnvironmentLayer(');
    final zones=court.indexOf('for(var i=0;i<5;i++)');
    final beings=court.indexOf('activeBeings:activeBeings');
    expect(weather,greaterThanOrEqualTo(0));
    expect(zones,greaterThan(weather));
    expect(beings,greaterThan(zones));
    expect(court.indexOf('_B259CourtEnvironmentLayer(',weather+1),-1);
  });

  test('B2.99 combat and action overlays remain above atmospheric weather',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    final weather=source.indexOf('// B2.99: atmospheric weather belongs');
    final action=source.indexOf('// Action and attack rings are Court-level overlays',weather);
    expect(weather,greaterThanOrEqualTo(0));
    expect(action,greaterThan(weather));
  });
}
