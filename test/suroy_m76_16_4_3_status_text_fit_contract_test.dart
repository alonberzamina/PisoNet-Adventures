import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.16.4.3 Suroy status text is constrained inside copied player panel', () {
    final source = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(
      source,
      contains(
        ':Row(mainAxisSize:statusOverride!=null?'
        'MainAxisSize.max:MainAxisSize.min,children:[',
      ),
    );
    expect(source, contains('if(statusOverride!=null)'));
    expect(source, contains('Expanded('));
    expect(source, contains('overflow:TextOverflow.ellipsis'));
    expect(source, contains('softWrap:false'));
  });
}
