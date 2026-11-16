import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_scenario.dart';
import 'package:pisonet_adventures/features/suroy/replay/presentation/suroy_replay_objective_presentation.dart';
void main(){test('M67 Escape destination telegraphs EXIT',(){
final s=const SuroyReplayRuntime().beginById(scenarioId:SuroyReplayScenarioCatalog.escapeId,seed:4);
final r=SuroyReplayObjectivePresentation.roleForHex(s,s.scenario.objective.extractionHex!);
expect(r,SuroyReplayObjectiveHexRole.escape);expect(SuroyReplayObjectivePresentation.roleLabel(r),'EXIT');});}
