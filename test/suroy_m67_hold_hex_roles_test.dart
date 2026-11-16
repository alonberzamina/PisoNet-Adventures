import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_scenario.dart';
import 'package:pisonet_adventures/features/suroy/replay/presentation/suroy_replay_objective_presentation.dart';
void main(){test('M67 Hold Ground marks HOLD hexes',(){
final s=const SuroyReplayRuntime().beginById(scenarioId:SuroyReplayScenarioCatalog.holdGroundId,seed:2);
for(final h in s.scenario.objective.holdHexes){expect(SuroyReplayObjectivePresentation.roleForHex(s,h),SuroyReplayObjectiveHexRole.hold);}});}
