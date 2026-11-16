import 'package:flutter/material.dart';

import '../domain/suroy_player_being.dart';

class SuroyPlayerBeingMarker extends StatelessWidget {
  const SuroyPlayerBeingMarker({
    super.key,
    required this.being,
  });

  final SuroyPlayerBeing being;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Allied ${being.kind.name}',
      child: Container(
        key: Key('m35_player_${being.runtimeId}'),
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xCC10201A),
          border: Border.all(
            color: const Color(0xFF7FD7A7),
            width: 1.5,
          ),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x55200000),
              blurRadius: 8,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              being.kind.name.substring(0, 1).toUpperCase(),
              style: const TextStyle(
                color: Color(0xFFD9FFE8),
                fontWeight: FontWeight.w900,
                fontSize: 12,
                height: 1,
              ),
            ),
            Text(
              '${being.hp}',
              key: Key('m35_player_hp_${being.runtimeId}'),
              style: const TextStyle(
                color: Color(0xFFE9FFF1),
                fontWeight: FontWeight.w700,
                fontSize: 8,
                height: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
