import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/court_integrity_audit.dart';

void main(){
  test('all production reference Courts pass the integrated audit',(){
    final reports=CourtIntegrityAuditor.auditProductionReferences();
    expect(reports.length,14);
    expect(reports.every((report)=>report.passed),isTrue);
    expect(reports.every((report)=>report.zones.length==5),isTrue);
  });

  test('Duwende resolves to both forest and village diagnostic zones',(){
    final biringan=CourtIntegrityAuditor.auditProductionReferences()
        .firstWhere((report)=>report.court.id=='biringan_03');
    bool hasDuwende(int zone)=>biringan.zones[zone].affinityBeings
        .any((being)=>being.id=='duwende');
    expect(hasDuwende(0),isTrue);
    expect(hasDuwende(1),isTrue);
    expect(hasDuwende(2),isFalse);
    expect(hasDuwende(3),isFalse);
    expect(hasDuwende(4),isFalse);
  });

  test('audit reports approved ambient effects on their real zones',(){
    final reports=CourtIntegrityAuditor.auditProductionReferences();
    final davao=reports.firstWhere((report)=>report.court.id=='davao_02');
    expect(davao.zones[2].ambientEffects.map((effect)=>effect.name),contains('waterRipples'));
    expect(davao.zones[3].ambientEffects.map((effect)=>effect.name),contains('geyser'));
    final siquijor=reports.firstWhere((report)=>report.court.id=='siquijor_01');
    expect(siquijor.zones[4].ambientEffects.map((effect)=>effect.name),contains('jumpingFish'));
  });

  test('audit screen stays outside normal player navigation',(){
    final screen=File('lib/features/dula/presentation/court_integrity_audit_screen.dart').readAsStringSync();
    final productionFiles=[
      'lib/app/pisonet_adventures_app.dart',
      'lib/features/home/presentation/home_screen.dart',
      'lib/features/home/presentation/play_screen.dart',
    ].map((path)=>File(path).readAsStringSync()).join();
    expect(screen.contains('kReleaseMode'),isTrue);
    expect(productionFiles.contains('CourtIntegrityAuditScreen'),isFalse);
  });
}
