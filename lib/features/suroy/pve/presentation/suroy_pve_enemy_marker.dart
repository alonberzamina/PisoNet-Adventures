import 'package:flutter/material.dart';

import '../domain/suroy_pve_enemy.dart';

class SuroyPveEnemyMarker extends StatelessWidget {
  const SuroyPveEnemyMarker({
    super.key,
    required this.enemy,
  });

  final SuroyPveEnemy enemy;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'GABA ${enemy.being.name}',
      child: Container(
        key: Key('m33_enemy_${enemy.runtimeId}'),
        width: 34,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xCC201116),
          border: Border.all(
            color: const Color(0xFFD55C65),
            width: 1.5,
          ),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x66200000),
              blurRadius: 8,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              enemy.being.name.substring(0, 1).toUpperCase(),
              style: const TextStyle(
                color: Color(0xFFFFC8C8),
                fontWeight: FontWeight.w900,
                fontSize: 12,
                height: 1,
              ),
            ),
            Text(
              '${enemy.hp}',
              key: Key('m34_enemy_hp_${enemy.runtimeId}'),
              style: const TextStyle(
                color: Color(0xFFFFE6E6),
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
