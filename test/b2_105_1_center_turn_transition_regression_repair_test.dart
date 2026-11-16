import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/enums/affinity_type.dart';
import 'package:pisonet_adventures/features/dula/domain/court_definition.dart';

void main(){
  final screen=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('B2.105.1 turn changes render once at Court center',(){
    expect(screen.contains('class _TurnChangeCenterOverlay'),isTrue);
    expect(screen.contains("ValueKey('turn-change-hidden')"),isTrue);
    expect(screen.contains(
      'final runtimeMessage=_trapActivationFeedback ?? _gameplayFeedback;',
    ),isTrue);
    expect(screen.contains(
      '_trapActivationFeedback ?? _gameplayFeedback ?? _turnTransitionText',
    ),isFalse);
  });

  test('B2.105.1 one-turn reminder remains once per player and round',(){
    expect(screen.contains('_oneActionWarningKeys'),isTrue);
    expect(screen.contains(
      r"'${match.round}:${match.currentPlayerId}'",
    ),isTrue);
  });

  test('B2.105.1 approved Biringan cemetery contract is current',(){
    final zone=CourtRegistry.biringanCourt03.zones[4];
    expect(zone.biome,CourtBiome.cemetery);
    expect(zone.affinity,CourtAffinity.enchanted);
    expect(zone.visualVariant,'vanishing_cemetery');
    expect(zone.effectiveAffinities,{AffinityType.enchanted});
  });
}
