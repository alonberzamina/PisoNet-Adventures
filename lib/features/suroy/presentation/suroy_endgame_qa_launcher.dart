import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../app/mythic_ui.dart';
import '../../../app/pisonet_ui_architecture.dart';
import '../domain/suroy_exploration_state.dart';
import 'suroy_adventure_hex_map_screen.dart';

/// Debug-only visual QA entry point for the authored Book 1 endgame sequence.
///
/// Every route uses [SuroyAdventureHexMapScreen] itself with ephemeral seeded
/// state. It never reads or writes the player's normal Story save.
import '../domain/suroy_book1_endgame_phase.dart';

class SuroyEndgameQaCheckpoint {
  const SuroyEndgameQaCheckpoint({
    required this.label,
    required this.phase,
    required this.mapId,
    this.kaptanSummoned = false,
  });

  final String label;
  final SuroyBook1EndgamePhase phase;
  final String mapId;
  final bool kaptanSummoned;
}
class SuroyEndgameQaLauncher extends StatelessWidget {
  static const List<SuroyEndgameQaCheckpoint> canonicalCheckpoints =
      <SuroyEndgameQaCheckpoint>[
    SuroyEndgameQaCheckpoint(label: 'CH16 - SIQUIJOR PRE-TELEPORT', phase: SuroyBook1EndgamePhase.ch16SiquijorPreTeleport, mapId: 'siquijor'),
    SuroyEndgameQaCheckpoint(label: 'CH16 - DAVAO ARRIVAL', phase: SuroyBook1EndgamePhase.ch16DavaoArrival, mapId: 'davao'),
    SuroyEndgameQaCheckpoint(label: 'CH16 - DAVAO HOLD GROUND', phase: SuroyBook1EndgamePhase.ch16DavaoHoldGround, mapId: 'davao'),
    SuroyEndgameQaCheckpoint(label: 'CH16 - TIYANAK BOSS', phase: SuroyBook1EndgamePhase.ch16DavaoTiyanakBoss, mapId: 'davao'),
    SuroyEndgameQaCheckpoint(label: 'CH16 - BIRINGAN ARRIVAL', phase: SuroyBook1EndgamePhase.ch16BiringanArrival, mapId: 'biringan'),
    SuroyEndgameQaCheckpoint(label: 'CH16 - BIRINGAN HOLD GROUND', phase: SuroyBook1EndgamePhase.ch16BiringanHoldGround, mapId: 'biringan'),
    SuroyEndgameQaCheckpoint(label: 'CH16 - MANANANGGAL BOSS', phase: SuroyBook1EndgamePhase.ch16BiringanManananggalBoss, mapId: 'biringan'),
    SuroyEndgameQaCheckpoint(label: 'CH16 - RETURN TO SIQUIJOR', phase: SuroyBook1EndgamePhase.ch16SiquijorReturn, mapId: 'siquijor'),
    SuroyEndgameQaCheckpoint(label: 'CH17 - SIQUIJOR HOLD GROUND', phase: SuroyBook1EndgamePhase.ch17SiquijorHoldGround, mapId: 'siquijor'),
    SuroyEndgameQaCheckpoint(label: 'CH17 - SIRENA BOSS', phase: SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss, mapId: 'siquijor'),
    SuroyEndgameQaCheckpoint(label: 'CH17 - SIRENA DEFEATED', phase: SuroyBook1EndgamePhase.ch17SiquijorSirenaDefeated, mapId: 'siquijor'),
    SuroyEndgameQaCheckpoint(label: 'CH17 - KAPRE DEFEAT CINEMATIC', phase: SuroyBook1EndgamePhase.ch17KapreDefeatCinematic, mapId: 'siquijor'),
    SuroyEndgameQaCheckpoint(label: 'CH18 - TRIO LAST STAND', phase: SuroyBook1EndgamePhase.ch18SiquijorTrioLastStand, mapId: 'siquijor'),
    SuroyEndgameQaCheckpoint(label: 'CH18 - LEGACY COIN SHINE MIGRATION', phase: SuroyBook1EndgamePhase.ch18CoinShineFogClearCinematic, mapId: 'siquijor'),
    SuroyEndgameQaCheckpoint(label: 'CH18 - NANAI ALITAPTAP REVEAL', phase: SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal, mapId: 'siquijor'),
    SuroyEndgameQaCheckpoint(label: 'CH19 - KAPTAN TRIBUTE', phase: SuroyBook1EndgamePhase.ch19KaptanTributeCinematic, mapId: 'siquijor'),
    SuroyEndgameQaCheckpoint(label: 'CH19 - KAPTAN SUMMONED', phase: SuroyBook1EndgamePhase.ch19KaptanTributeCinematic, mapId: 'siquijor', kaptanSummoned: true),
  ];

  const SuroyEndgameQaLauncher({super.key});

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) {
      return const PisonetScreenScaffold(
        title: 'SUROY', baybayin: '',
        body: MythicPageBody(child: OrnateFrame(
          child: Text('Endgame QA is available only in debug builds.'))),
      );
    }

    return PisonetScreenScaffold(
      title: 'SUROY ENDGAME QA', baybayin: '',
      body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            ...canonicalCheckpoints.map(
              (checkpoint) => _QaEntry(
                label: checkpoint.label,
                subtitle: 'Canonical phase checkpoint',
                onTap: () => _openCanonical(context, checkpoint),
              ),
            ),
            const OrnateFrame(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'DEBUG ONLY · EPHEMERAL',
                    style: TextStyle(
                      fontFamily: 'Cinzel',
                      color: MythicColors.brassBright,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'These checkpoints bypass normal Continue Story and do not overwrite campaign, exploration, or party saves.',
                    style: TextStyle(color: MythicColors.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _QaEntry(
              label: 'CHAPTER 16 — SIQUIJOR LEVIATHAN',
              subtitle: 'VN cutscene over Court 15 → Teleport Coin → Davao Opening',
              onTap: () => _open(
                context,
                mapId: SuroyBook1MapIds.siquijor,
                preset: SuroyEndgameQaPreset.chapter16SiquijorLeviathan,
              ),
            ),
            const SizedBox(height: 6),
            _QaEntry(
              label: 'DAVAO — OPENING FORMATION',
              subtitle: 'Court 16 · Aswang / Kapre / Duwende / Tikbalang',
              onTap: () => _open(
                context,
                mapId: SuroyBook1MapIds.davao,
                preset: SuroyEndgameQaPreset.davaoOpening,
              ),
            ),
            _QaEntry(
              label: 'DAVAO — WAVE 3/3',
              subtitle: 'Seed all three Hold Ground pressure waves',
              onTap: () => _open(
                context,
                mapId: SuroyBook1MapIds.davao,
                preset: SuroyEndgameQaPreset.davaoWave3,
              ),
            ),
            _QaEntry(
              label: 'DAVAO — TIYANAK REVEAL',
              subtitle: 'Reveal the authored hidden-boss hex',
              onTap: () => _open(
                context,
                mapId: SuroyBook1MapIds.davao,
                preset: SuroyEndgameQaPreset.davaoTiyanakReveal,
              ),
            ),
            const SizedBox(height: 10),
            _QaEntry(
              label: 'BIRINGAN — OPENING FORMATION',
              subtitle: 'Court 17 · preserved canonical allied formation',
              onTap: () => _open(
                context,
                mapId: SuroyBook1MapIds.biringan,
                preset: SuroyEndgameQaPreset.biringanOpening,
              ),
            ),
            _QaEntry(
              label: 'BIRINGAN — WAVE 3/3',
              subtitle: 'Seed all three Hold Ground pressure waves',
              onTap: () => _open(
                context,
                mapId: SuroyBook1MapIds.biringan,
                preset: SuroyEndgameQaPreset.biringanWave3,
              ),
            ),
            _QaEntry(
              label: 'BIRINGAN — MANANANGGAL REVEAL',
              subtitle: 'Reveal the authored hidden-boss hex',
              onTap: () => _open(
                context,
                mapId: SuroyBook1MapIds.biringan,
                preset: SuroyEndgameQaPreset.biringanManananggalReveal,
              ),
            ),
          ],
      ),
    );
  }

  static void _openCanonical(
    BuildContext context,
    SuroyEndgameQaCheckpoint checkpoint,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SuroyAdventureHexMapScreen(
          mapId: checkpoint.mapId,
          storyFacing: true,
          qaPreset: SuroyEndgameQaPreset.canonicalPhase,
          qaCanonicalPhase: checkpoint.phase,
          qaStartAtKaptanCoinLesson: checkpoint.phase ==
              SuroyBook1EndgamePhase.ch19KaptanTributeCinematic &&
              !checkpoint.kaptanSummoned,
          qaStartAtKaptanSummoned: checkpoint.kaptanSummoned,
        ),
      ),
    );
  }
  static void _open(
    BuildContext context, {
    required String mapId,
    required SuroyEndgameQaPreset preset,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SuroyAdventureHexMapScreen(
          mapId: mapId,
          storyFacing: true,
          qaPreset: preset,
        ),
      ),
    );
  }
}

class _QaEntry extends StatelessWidget {
  const _QaEntry({
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  final String label;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: OrnateFrame(
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              label,
              style: const TextStyle(
                fontFamily: 'Cinzel',
                color: MythicColors.brassBright,
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                subtitle,
                style: const TextStyle(color: MythicColors.muted),
              ),
            ),
            trailing: const Icon(
              Icons.chevron_right,
              color: MythicColors.brassBright,
            ),
            onTap: onTap,
          ),
        ),
      );
}
