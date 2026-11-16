import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('UI-M27.3.1 bundles every Account artwork asset', () async {
    const assets = <String>[
      'assets/ui/mockup_graphics/account/account_avatar.png',
      'assets/ui/mockup_graphics/account/rank_emblem.png',
      'assets/ui/mockup_graphics/account/profile_emblem.png',
      'assets/ui/mockup_graphics/account/record_emblem.png',
      'assets/ui/mockup_graphics/account/achievements_emblem.png',
      'assets/ui/mockup_graphics/account/manage_emblem.png',
      'assets/ui/mockup_graphics/account/cloud_emblem.png',
    ];

    for (final asset in assets) {
      final data = await rootBundle.load(asset);
      expect(data.lengthInBytes, greaterThan(0), reason: asset);
    }
  });
}
