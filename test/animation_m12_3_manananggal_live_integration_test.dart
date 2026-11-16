import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final source = File('lib/features/dula/presentation/being_battle_art.dart')
      .readAsStringSync();

  test('M12.3 live renderer selects production upper atlas', () {
    expect(source, contains('assets/beings/manananggal_production_atlas/'));
    expect(source, contains('manananggalDagitPoseName(manananggalProgress)'));
  });

  test('M12.3 lower body uses anchored production frames only', () {
    expect(
      source,
      contains(r'manananggal_lower_$manananggalLowerFrameName.png'),
    );
    expect(source, contains("ManananggalAnimationState.move=>'idle_1'"));
    expect(source, contains("ManananggalAnimationState.dagit=>'idle_1'"));
    expect(source, contains("ManananggalAnimationState.hagupit=>'idle_1'"));
    expect(source, contains("ManananggalAnimationState.pagaspas=>'idle_1'"));
  });

  test('M12.3 production skill FX are wired into live renderer', () {
    expect(
      source,
      contains('assets/beings/manananggal_production_fx/dagit_fx.png'),
    );
    expect(
      source,
      contains('assets/beings/manananggal_production_fx/hagupit_fx.png'),
    );
    expect(
      source,
      contains('assets/beings/manananggal_production_fx/pagaspas_fx.png'),
    );
    expect(
      source,
      contains('assets/beings/manananggal_production_fx/hit_fx.png'),
    );
    expect(source, contains('manananggalHitEffectKey'));
  });

  test('M12.3 does not alter Manananggal gameplay timing contracts', () {
    final runtime = File(
      'lib/features/dula/presentation/manananggal_animation_runtime.dart',
    ).readAsStringSync();
    expect(runtime, contains('Duration(milliseconds: 900)'));
    expect(runtime, contains('impactProgress: .58'));
    expect(runtime, contains('Duration(milliseconds: 1080)'));
    expect(runtime, contains('releaseProgress: .40'));
    expect(runtime, contains('impactProgress: .68'));
    expect(runtime, contains('Duration(milliseconds: 1320)'));
    expect(runtime, contains('releaseProgress: .56'));
  });

  test('M12.3 required staged production assets exist', () {
    for (final path in [
      'assets/beings/manananggal_production_atlas/manananggal_right_idle_1.png',
      'assets/beings/manananggal_production_atlas/manananggal_left_idle_1.png',
      'assets/beings/manananggal_production_atlas/manananggal_lower_idle_1.png',
      'assets/beings/manananggal_production_fx/dagit_fx.png',
      'assets/beings/manananggal_production_fx/hagupit_fx.png',
      'assets/beings/manananggal_production_fx/pagaspas_fx.png',
      'assets/beings/manananggal_production_fx/hit_fx.png',
    ]) {
      expect(File(path).existsSync(), isTrue, reason: path);
    }
  });

  test('obsolete provisional Manananggal painters are removed', () {
    expect(source, isNot(contains('class _ManananggalDagitPainter')));
    expect(source, isNot(contains('class _ManananggalHagupitPainter')));
    expect(source, isNot(contains('class _ManananggalPagaspasPainter')));
  });

  test('M13.4A supersedes legacy inline Hagupit frame routing', () {
    final source = File('lib/features/dula/presentation/being_battle_art.dart')
        .readAsStringSync();
    expect(source, contains("import 'manananggal_hagupit_presentation.dart';"));
    expect(source, contains('manananggalHagupitPoseName('));
    expect(source, contains('facesRight:_facesRight'));
  });

  test('M13.5A supersedes legacy inline Pagaspas frame routing', () {
    final source = File('lib/features/dula/presentation/being_battle_art.dart')
        .readAsStringSync();
    expect(
      source,
      contains("import 'manananggal_pagaspas_presentation.dart';"),
    );
    expect(source, contains('manananggalPagaspasPoseName('));
    expect(source, contains('facesRight:_facesRight'));
  });

  test('M13.7C supersedes legacy inline Hit frame routing', () {
    final source = File('lib/features/dula/presentation/being_battle_art.dart')
        .readAsStringSync();
    expect(source, contains("import 'manananggal_hit_presentation.dart';"));
    expect(source, contains('manananggalHitPoseName('));
    expect(source, contains('facesRight:_facesRight'));
    expect(source, contains('manananggalHitEffectKey'));
    expect(
      source,
      contains('assets/beings/manananggal_production_fx/hit_fx.png'),
    );
  });
}
