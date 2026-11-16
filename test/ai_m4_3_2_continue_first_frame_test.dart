import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('Court saves the AI session before its route is popped',(){
    final leaveCourt=source
        .split('void _leaveCourt(){').last
        .split('@override\n  void dispose()').first;

    expect(leaveCourt.indexOf('_saveB254Session();'),greaterThanOrEqualTo(0));
    expect(
      leaveCourt.indexOf('Navigator.maybePop(context);'),
      greaterThan(leaveCourt.indexOf('_saveB254Session();')),
    );
    expect(source.contains('onPressed:_leaveCourt'),isTrue);
  });
}
