import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main(){
  test('B2.101.1 Court orientation is landscape on every device',(){
    final source=File('lib/app/orientation_policy.dart').readAsStringSync();
    final courtPolicy=source.substring(source.indexOf('applyCourtPolicy'));
    expect(courtPolicy,contains('DeviceOrientation.landscapeLeft'));
    expect(courtPolicy,contains('DeviceOrientation.landscapeRight'));
    expect(courtPolicy,isNot(contains('isTablet')));
  });

  test('B2.101.1 Nanai portrait assets have genuine alpha channels',(){
    for(final path in const [
      'assets/tutorial/nanai/balete_herbalist.png',
      'assets/tutorial/nanai/agimat_scholar.png',
      'assets/tutorial/nanai/night_ritualist.png',
    ]){
      final bytes=File(path).readAsBytesSync();
      expect(bytes[25],equals(6),reason:path);
    }
  });
}
