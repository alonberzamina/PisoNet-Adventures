import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_scenario.dart';
import 'package:pisonet_adventures/features/suroy/replay/presentation/suroy_replay_objective_presentation.dart';
void main(){test('M67 Defense marks DEFEND hex',(){
final s=const SuroyReplayRuntime().beginById(scenarioId:SuroyReplayScenarioCatalog.defenseId,seed:3);
final h=s.scenario.objective.defenseHexes.first;
expect(SuroyReplayObjectivePresentation.roleForHex(s,h),SuroyReplayObjectiveHexRole.defend);});}
