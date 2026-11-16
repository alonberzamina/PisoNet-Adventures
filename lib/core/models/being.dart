import '../enums/being_role.dart';
import '../enums/biome_type.dart';
import '../enums/affinity_type.dart';

class Being {
  const Being({
    required this.id,
    required this.name,
    required this.originalLocation,
    required this.role,
    required this.primaryBiome,
    this.affinityBiomes=const <BiomeType>{},
    this.affinities=const <AffinityType>{},
    required this.chargeCost,
    required this.traits,
  });

  final String id;
  final String name;
  final String originalLocation;
  final BeingRole role;
  final BiomeType primaryBiome;
  /// Empty preserves legacy single-affinity Beings through [primaryBiome].
  /// Explicit sets support approved multi-affinity Beings such as Duwende.
  final Set<BiomeType> affinityBiomes;
  /// New Beings may declare habitat/essence affinities directly. Existing
  /// Being data continues through [affinityBiomes] without behavior changes.
  final Set<AffinityType> affinities;
  Set<AffinityType> get effectiveAffinities=>affinities.isNotEmpty
      ?affinities
      :(affinityBiomes.isEmpty
          ?<AffinityType>{primaryBiome.affinityType}
          :affinityBiomes.map((biome)=>biome.affinityType).toSet());
  Set<BiomeType> get effectiveAffinityBiomes =>
      effectiveAffinities
          .map((affinity)=>affinity.legacyBiomeType)
          .whereType<BiomeType>()
          .toSet();
  final int chargeCost;
  final List<String> traits;
}
