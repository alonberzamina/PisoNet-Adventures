import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('Android orientation is route-aware rather than statically landscape locked',(){
    final source=File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    final policy=File('lib/app/orientation_policy.dart').readAsStringSync();
    expect(source.contains('android:screenOrientation="landscape"'),isFalse);
    expect(policy.contains('DeviceOrientation.portraitUp'),isTrue);
    expect(policy.contains('DeviceOrientation.landscapeLeft'),isTrue);
    expect(policy.contains('isTablet'),isTrue);
    expect(policy.contains('unrestricted'),isTrue);
  });

  test('iOS supports landscape orientations',(){
    final source=File('ios/Runner/Info.plist').readAsStringSync();
    expect(source.contains('UIInterfaceOrientationLandscapeLeft'),isTrue);
    expect(source.contains('UIInterfaceOrientationLandscapeRight'),isTrue);
  });
}
