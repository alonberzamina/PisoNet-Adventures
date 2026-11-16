import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_court_3x10_foundation.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_endgame_court_catalog.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_hex_rules.dart';

void main() {
  test('M76.15 Suroy source has no Dula court HUD or rendering dependency', () {
    final root = Directory('lib/features/suroy');
    final dartFiles = root
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));

    final forbidden = <RegExp>[
      RegExp("import\\s+['\"][^'\"]*features/dula/"),
      RegExp("import\\s+['\"][^'\"]*(?:\\.\\./)+dula/"),
      RegExp(r'ApprovedDula[A-Za-z0-9_]*'),
      RegExp(r'DulaCourtVisualBeing'),
      RegExp(r'DulaParityCourtControls'),
      RegExp(r'ApprovedCourt3x10(?:Foundation|Renderer|Layout)'),
      RegExp(r'shared/presentation/approved_dula'),
      RegExp(r'approved_production_being_figure'),
    ];

    final violations = <String>[];
    for (final file in dartFiles) {
      final source = file.readAsStringSync();
      for (final pattern in forbidden) {
        if (pattern.hasMatch(source)) {
          violations.add('${file.path}: ${pattern.pattern}');
        }
      }
    }

    expect(violations, isEmpty, reason: violations.join('\n'));
  });

  test('M76.15 rejected shared presentation adapters are removed', () {
    for (final path in <String>[
      'lib/features/shared/presentation/approved_dula_battle_hud.dart',
      'lib/features/shared/presentation/approved_dula_combat_hud_parity.dart',
      'lib/features/shared/presentation/approved_dula_court_parity.dart',
      'lib/features/shared/presentation/approved_production_being_figure.dart',
    ]) {
      expect(File(path).existsSync(), isFalse, reason: path);
    }
  });

  test('M76.15 Suroy owns a complete 3x10 coordinate topology', () {
    expect(SuroyCourt3x10Foundation.hexCount, 30);
    expect(SuroyCourt3x10Foundation.rowCount, 3);
    expect(SuroyCourt3x10Foundation.columnCount, 10);

    for (var hex = 0; hex < SuroyCourt3x10Foundation.hexCount; hex++) {
      final coordinate = SuroyCourt3x10Foundation.coordinates(hex);
      expect(
        SuroyCourt3x10Foundation.globalHexAt(coordinate.$1, coordinate.$2),
        hex,
      );
      for (final neighbor in SuroyHexRules.adjacentHexes(hex)) {
        expect(SuroyHexRules.adjacentHexes(neighbor), contains(hex));
      }
    }

    expect(SuroyHexRules.displayNumber(4), 1);
    expect(SuroyHexRules.displayNumber(29), 10);
    expect(SuroyHexRules.displayNumber(0), 21);
  });

  test('M76.15 copied Siquijor affinities follow visible hex labels', () {
    final court = SuroyEndgameCourtCatalog.siquijor;

    Set<String> atVisible(int visible) {
      final zeroBased = visible - 1;
      final row = zeroBased ~/ SuroyHexRules.columnCount;
      final column = zeroBased % SuroyHexRules.columnCount;
      final globalHex = SuroyHexRules.globalHexAt(row, column);
      return court.affinitiesAt(globalHex);
    }

    expect(atVisible(1), <String>{'forest', 'village'});
    expect(atVisible(3), <String>{'village'});
    expect(atVisible(5), <String>{'forest'});
    expect(atVisible(13), <String>{'forest'});
    expect(atVisible(15), <String>{'clearing'});
    expect(atVisible(21), <String>{'forest', 'village'});
    expect(atVisible(23), <String>{'village', 'forest'});
    expect(atVisible(27), <String>{'clearing'});
    expect(atVisible(28), <String>{'coast'});
  });

  test('M76.15 QA and Story mount only Suroy-owned presentation', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final figure = File(
      'lib/features/suroy/presentation/suroy_endgame_being_figure.dart',
    ).readAsStringSync();

    expect(screen, contains('SuroyCourt3x10Renderer('));
    expect(screen, contains('SuroyEndgameHud('));
    expect(screen, contains('if (widget.isEphemeralQa || _isEndgameCombat)'));
    expect(screen, contains('body: SafeArea(child: courtSurface)'));
    expect(screen, isNot(contains("title: Text('SUROY ENDGAME QA")));
    expect(screen, isNot(contains('ApprovedDula')));
    expect(screen, isNot(contains('ApprovedCourt3x10')));

    expect(figure, contains("import 'being_runtime/being_battle_art.dart';"));
    expect(figure, contains('SuroyBeingBattleFigure('));
  });
}
