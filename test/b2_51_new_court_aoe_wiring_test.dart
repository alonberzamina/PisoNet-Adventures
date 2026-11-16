import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final source = File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('B2.51 wires AOE preview and resolution only into live New Court', () {
    expect(source.contains('B2.51: AOE attacks use'), isTrue);
    expect(source.contains('widget.liveGameplay && !widget.tutorialMode && attack.area!=AreaPattern.single'), isTrue);
    expect(source.contains('void _resolveSelectedAoe()'), isTrue);
    expect(source.contains('match.resolveSelectedAoe()'), isTrue);
    expect(source.contains('aoeAffectedZones:_liveMatch?.selectedAoeAffectedZones'), isFalse);
    expect(source.contains('aoeAffectedZones:widget.liveGameplay && !widget.tutorialMode?'), isTrue);
  });

  test('B2.51 renders legal and affected AOE footprints', () {
    expect(source.contains('legalAoePrimaryZones'), isTrue);
    expect(source.contains('legalAoeLocals'), isTrue);
    expect(source.contains('affectedAoeLocals'), isTrue);
    expect(source.contains('primaryAoeLocals'), isTrue);
    expect(source.contains('const Color(0xFFFFD166)'), isTrue);
  });

  test('B2.51 gives every damaged AOE target combat feedback', () {
    expect(source.contains('final losses=<String,int>{};'), isTrue);
    expect(source.contains('_recoilPulseByInstance[entry.key]'), isTrue);
    expect(source.contains('_floatingDamageByInstance[entry.key]=entry.value'), isTrue);
  });
}
