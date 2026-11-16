import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_scenario.dart';
import 'package:pisonet_adventures/features/suroy/replay/presentation/suroy_replay_objective_presentation.dart';
void main(){test('M67 action enables only on legal exact hex',(){
final s=const SuroyReplayRuntime().beginById(scenarioId:SuroyReplayScenarioCatalog.escapeId,seed:6);
expect(SuroyReplayObjectivePresentation.actionReady(s,selectedBeingHex:s.scenario.objective.extractionHex),isTrue);
expect(SuroyReplayObjectivePresentation.actionReady(s,selectedBeingHex:0),isFalse);});}
