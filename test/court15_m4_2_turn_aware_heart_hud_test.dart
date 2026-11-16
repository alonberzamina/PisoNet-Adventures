import 'dart:io';

import 'package:pisonet_adventures/features/dula/presentation/court15_heart_hud_visibility.dart';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('device owner Hearts are permanent and idle opponent Hearts are hidden',(){
    expect(
      Court15HeartHudVisibility.shouldShow(
        locallyOwned:true,
        directTarget:false,
        attackHeld:false,
        impact:false,
      ),
      isTrue,
    );
    expect(
      Court15HeartHudVisibility.shouldShow(
        locallyOwned:false,
        directTarget:false,
        attackHeld:false,
        impact:false,
      ),
      isFalse,
    );
  });

  test('opponent Hearts appear for every phase of a direct Bisig attack',(){
    expect(
      Court15HeartHudVisibility.shouldShow(
        locallyOwned:false,
        directTarget:true,
        attackHeld:false,
        impact:false,
      ),
      isTrue,
    );
    expect(
      Court15HeartHudVisibility.shouldShow(
        locallyOwned:false,
        directTarget:false,
        attackHeld:true,
        impact:false,
      ),
      isTrue,
    );
    expect(
      Court15HeartHudVisibility.shouldShow(
        locallyOwned:false,
        directTarget:false,
        attackHeld:false,
        impact:true,
      ),
      isTrue,
    );
  });

  test('Court HUD uses the visibility policy without enabling the HUD as a Court 15 target',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(source,contains('mayaHeartsVisible:Court15HeartHudVisibility.shouldShow('));
    expect(source,contains('diegoHeartsVisible:Court15HeartHudVisibility.shouldShow('));
    expect(source,contains('mayaTargetable:_courtDefinition.usesHexEngagement?false:_mayaTargetable'));
    expect(source,contains('diegoTargetable:_courtDefinition.usesHexEngagement?false:_diegoTargetable'));
    expect(source,contains("if(heartText.isNotEmpty)Text(heartText"));
  });
}
