import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final app=File('lib/app/pisonet_adventures_app.dart').readAsStringSync();
  final roles=File('lib/app/accessibility_text.dart').readAsStringSync();
  final collection=File('lib/features/coins/presentation/collection_screen.dart').readAsStringSync();
  final lore=File('lib/features/coins/presentation/coin_detail_screen.dart').readAsStringSync();
  final court=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();

  test('A1.3 defines reading interface and tactical scale tiers',(){
    expect(roles,contains('enum AccessibilityTextRole { reading, interface, tactical }'));
    expect(app,contains('final interfaceScale=readingScale.clamp(1.0,1.25).toDouble()'));
    expect(app,contains('tacticalScale:1.0'));
  });

  test('A1.3 caps Collection while preserving full Lore reading scale',(){
    expect(collection,contains('AccessibilityTextRole.interface'));
    expect(lore,contains('AccessibilityTextRole.reading'));
  });

  test('A1.3 fixes Court action circles and HUD while scaling Nanai guidance',(){
    expect(court,contains('role:AccessibilityTextRole.tactical'));
    expect(court,contains("label:'DETAILS'"));
    expect(court,contains("AccessibilityTextScope(role:AccessibilityTextRole.reading,child:Text(body"));
    expect(court,contains("AccessibilityTextScope(role:AccessibilityTextRole.reading,child:Text('DO THIS: \$action'"));
  });
}
