import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_scenario.dart';
import 'package:pisonet_adventures/features/suroy/replay/presentation/suroy_replay_objective_presentation.dart';
void main(){test('M67 ritual hexes telegraph KNOT',(){
final s=const SuroyReplayRuntime().beginById(scenarioId:SuroyReplayScenarioCatalog.ritualDisruptionId,seed:5);
for(final h in s.scenario.objective.ritualHexes){final r=SuroyReplayObjectivePresentation.roleForHex(s,h);
expect(r,SuroyReplayObjectiveHexRole.ritual);expect(SuroyReplayObjectivePresentation.roleLabel(r),'KNOT');}});}
