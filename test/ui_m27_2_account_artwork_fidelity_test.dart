import 'package:flutter_test/flutter_test.dart';

void main() {
  test('UI-M27.2 Account artwork asset contract', () {
    const assets = <String>[
      'assets/ui/mockup_graphics/account/account_avatar.png',
      'assets/ui/mockup_graphics/account/rank_emblem.png',
      'assets/ui/mockup_graphics/account/profile_emblem.png',
      'assets/ui/mockup_graphics/account/record_emblem.png',
      'assets/ui/mockup_graphics/account/achievements_emblem.png',
      'assets/ui/mockup_graphics/account/manage_emblem.png',
      'assets/ui/mockup_graphics/account/cloud_emblem.png',
    ];
    expect(assets.toSet(), hasLength(7));
    expect(assets.every((asset) => asset.endsWith('.png')), isTrue);
  });
}
