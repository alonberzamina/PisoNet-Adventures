import '../../../../core/enums/affinity_type.dart';

enum AffinityEffectType { type1, type2 }

class AffinityHealingPolicy{
  const AffinityHealingPolicy._();
  static int potential({
    required AffinityEffectType type,
    required Set<AffinityType> beingAffinities,
    required Set<AffinityType> zoneAffinities,
  }){
    final matched=beingAffinities.intersection(zoneAffinities).length;
    if(matched==0 || zoneAffinities.isEmpty)return 0;
    if(type==AffinityEffectType.type1)return 8;
    return (8*matched/zoneAffinities.length).round().clamp(0,15).toInt();
  }
}
