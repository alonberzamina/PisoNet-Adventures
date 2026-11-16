import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../domain/court_integrity_audit.dart';

/// Developer-only Court contract viewer. It is intentionally absent from the
/// player navigation graph and refuses to expose audit details in release mode.
class CourtIntegrityAuditScreen extends StatelessWidget {
  const CourtIntegrityAuditScreen({super.key});

  @override
  Widget build(BuildContext context){
    if(kReleaseMode){
      return const Scaffold(body:Center(child:Text('Development audit unavailable')));
    }
    final reports=CourtIntegrityAuditor.auditProductionReferences();
    return Scaffold(
      backgroundColor:const Color(0xff081711),
      appBar:AppBar(
        backgroundColor:const Color(0xff0d241a),
        foregroundColor:Colors.white,
        title:const Text('COURT INTEGRITY AUDIT'),
      ),
      body:ListView.separated(
        padding:const EdgeInsets.all(16),
        itemCount:reports.length,
        separatorBuilder:(_,_)=>const SizedBox(height:14),
        itemBuilder:(context,index)=>_CourtAuditCard(report:reports[index]),
      ),
    );
  }
}

class _CourtAuditCard extends StatelessWidget {
  const _CourtAuditCard({required this.report});
  final CourtAuditReport report;

  @override
  Widget build(BuildContext context){
    final statusColor=report.passed?const Color(0xff65d987):const Color(0xffff726f);
    return Card(
      color:const Color(0xff112b20),
      clipBehavior:Clip.antiAlias,
      child:ExpansionTile(
        initiallyExpanded:true,
        iconColor:Colors.white70,
        collapsedIconColor:Colors.white70,
        title:Text('${report.court.location} — ${report.court.name}',
          style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w700)),
        subtitle:Text(report.passed?'PASS':'${report.issues.length} ALIGNMENT ERROR(S)',
          style:TextStyle(color:statusColor,fontWeight:FontWeight.w800)),
        children:[
          if(!report.passed)
            ...report.issues.map((issue)=>ListTile(
              dense:true,
              leading:const Icon(Icons.error_outline,color:Color(0xffff726f)),
              title:Text(issue,style:const TextStyle(color:Colors.white70)),
            )),
          SingleChildScrollView(
            scrollDirection:Axis.horizontal,
            padding:const EdgeInsets.fromLTRB(12,4,12,14),
            child:DataTable(
              headingTextStyle:const TextStyle(color:Color(0xffe0b84b),fontWeight:FontWeight.w700),
              dataTextStyle:const TextStyle(color:Colors.white70,fontSize:12),
              columns:const [
                DataColumn(label:Text('ZONE')),
                DataColumn(label:Text('BIOME / AFFINITY')),
                DataColumn(label:Text('TERRAIN')),
                DataColumn(label:Text('VISUAL')),
                DataColumn(label:Text('AMBIENT')),
                DataColumn(label:Text('AFFINITY BEINGS')),
              ],
              rows:report.zones.map((entry)=>DataRow(cells:[
                DataCell(Text(entry.zone.environmentLabel??entry.zone.label)),
                DataCell(Text('${entry.zone.biome.name} / ${entry.zone.effectiveAffinities.map((affinity)=>affinity.name).join(' + ')}')),
                DataCell(Text(entry.zone.terrainTags.map((tag)=>tag.name).join(', '))),
                DataCell(Text(entry.zone.visualVariant)),
                DataCell(Text(entry.ambientEffects.isEmpty
                    ?'none':entry.ambientEffects.map((effect)=>effect.name).join(', '))),
                DataCell(Text(entry.affinityBeings.map((being)=>being.name).join(', '))),
              ])).toList(growable:false),
            ),
          ),
        ],
      ),
    );
  }
}
