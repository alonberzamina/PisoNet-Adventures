import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main(){
  final court=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
  final screens=File('lib/features/home/presentation/approved_screens.dart').readAsStringSync();

  test('saved Dula session retains its AI launch identity',(){
    expect(court.contains('static SavedAiDulaLaunch? get savedAiDulaLaunch'),isTrue);
    expect(court.contains('aiPlayerId:widget.aiPlayerId'),isTrue);
    expect(court.contains('aiDifficulty:widget.aiDifficulty'),isTrue);
    expect(court.contains('battleTray:Map<String,int>.from(widget.battleTray)'),isTrue);
    expect(court.contains('courtId:widget.courtId'),isTrue);
  });

  test('Dula vs AI screens expose the resumable battle',(){
    expect(screens.contains('Future<void> _openSavedAiDula'),isTrue);
    expect(screens.contains("label:'CONTINUE DULA VS AI'"),isTrue);
    expect(screens.contains('resumeSavedSession:true'),isTrue);
    expect(screens.contains('aiPlayerId:saved.aiPlayerId'),isTrue);
    expect(screens.contains('aiDifficulty:saved.aiDifficulty'),isTrue);
  });
}
