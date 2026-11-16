import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  const manifestPath = 'docs/manananggal_m13_1_artwork_workflow.json';

  Map<String, dynamic> loadManifest() {
    return jsonDecode(File(manifestPath).readAsStringSync())
        as Map<String, dynamic>;
  }

  test('M13.1 locks Sirena-style complete-pose artwork production', () {
    expect(File(manifestPath).existsSync(), isTrue);
    final manifest = loadManifest();
    final policy = manifest['artwork_policy'] as Map<String, dynamic>;

    expect(policy['canonical_character_design_is_visual_reference'], isTrue);
    expect(policy['each_pose_is_a_complete_standalone_png'], isTrue);
    expect(policy['each_pose_is_individually_authored'], isTrue);
    expect(policy['single_master_sheet_crop_workflow_allowed'], isFalse);
    expect(policy['cut_and_splice_body_parts_allowed'], isFalse);
    expect(policy['cropped_limb_repositioning_allowed'], isFalse);
    expect(policy['puppet_warp_from_canonical_png_allowed'], isFalse);
    expect(policy['runtime_horizontal_mirroring_allowed'], isFalse);
    expect(policy['redesign_character_identity_allowed'], isFalse);
  });

  test('M13.1 preserves two authored ownership directions', () {
    final manifest = loadManifest();
    final direction = manifest['direction_policy'] as Map<String, dynamic>;

    expect(direction['maya_owned'], 'right');
    expect(direction['diego_owned'], 'left');
    expect(direction['both_directions_require_authored_artwork'], isTrue);
  });

  test('M13.1 defines complete upper semantic pose inventory', () {
    final manifest = loadManifest();
    final poses = (manifest['upper_pose_targets'] as List).cast<String>();

    for (final required in <String>[
      'idle_1', 'idle_2', 'idle_3', 'alert',
      'move_1', 'move_2', 'move_3',
      'dagit_1', 'dagit_2', 'dagit_3',
      'hagupit_1', 'hagupit_2', 'hagupit_3',
      'pagaspas_1', 'pagaspas_2', 'pagaspas_3',
      'hit_1', 'hit_2', 'summon', 'defeat', 'victory',
    ]) {
      expect(poses, contains(required));
    }
  });

  test('M13.1 lower body has dedicated defeat but no illegal action poses', () {
    final manifest = loadManifest();
    final lower = (manifest['lower_pose_targets'] as List).cast<String>();
    final forbidden =
        (manifest['forbidden_lower_pose_targets'] as List).cast<String>();

    expect(lower, contains('defeat'));
    expect(lower, containsAll(<String>['hit_1', 'hit_2']));
    expect(forbidden, containsAll(<String>[
      'move_1', 'dagit_1', 'hagupit_1', 'pagaspas_1',
    ]));
  });

  test('M13.1 keeps current atlas live until authored replacement is certified', () {
    final manifest = loadManifest();
    final gate = manifest['acceptance_gate'] as Map<String, dynamic>;

    expect(manifest['current_live_atlas'],
        'assets/beings/manananggal_production_atlas');
    expect(manifest['replacement_atlas'],
        'assets/beings/manananggal_pose_atlas_v2');
    expect(manifest['replacement_atlas_status'], 'authoring_required');
    expect(gate['do_not_switch_live_renderer_until_all_required_pose_art_exists'],
        isTrue);
    expect(gate['major_skills_must_remain_recognizable_with_vfx_hidden'], isTrue);
    expect(gate['validate_at_actual_court_scale'], isTrue);
    expect(gate['preserve_gameplay_rules_and_balance'], isTrue);
  });
}
