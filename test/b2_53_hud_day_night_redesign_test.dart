import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final source = File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();

    test(
      'B2.53 uses dynamic red turn orbs above five blue ALN orbs at identical size',
      () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    final compact = source.replaceAll(RegExp(r'\s+'), '');

    // B2.53 visual language remains: red action row is generated from
    // maxActions and the blue ALN row remains five fixed orbs.
    expect(
      compact,
      contains('children:List.generate(maxActions,(i)=>Padding('),
    );
    expect(
      compact,
      contains('children:List.generate(5,(i)=>Padding('),
    );

    // Dev/Test Dula may supply 3, 4, or 5. Production fallback stays 3.
    expect(
      compact,
      contains(
        'maxActions:_liveMatch?.maxActionsPerTurn??3,',
      ),
    );
    expect(
      compact,
      contains(
        'actions:_displayActions'
        '.clamp(0,_liveMatch?.maxActionsPerTurn??3)'
        '.toInt(),',
      ),
    );

    // Red and blue orb rows continue to use the same orb size.
    expect(
      RegExp(r'size:14\*chromeScale,').allMatches(compact).length,
      greaterThanOrEqualTo(2),
    );
  });

  test('B2.53 moves action presentation out of top HUD and adds day night cycle medallion', () {
    expect(source.contains("_chip('•\$actions')"), isFalse);
    expect(source.contains('_DayNightCycleMedallion('), isTrue);
    expect(source.contains("_chip('R\$round')"), isTrue);
    expect(source.contains('((round-1)%5)<3'), isTrue);
  });

  test('B2.53 environmental cycle can shift independently of battle round', () {
    expect(source.contains('int _dayNightCycleShift=0;'), isTrue);
    expect(source.contains('_displayRound+_dayNightCycleShift'), isTrue);
  });

  test('B2.53 PASS uses larger gold treatment', () {
    expect(source.contains('final passWidth=75*chromeScale;'), isTrue);
    expect(source.contains('height:34*chromeScale'), isTrue);
    expect(source.contains('backgroundColor:const Color(0xFFD0A84E)'), isTrue);
  });
}
