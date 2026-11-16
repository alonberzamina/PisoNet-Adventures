import 'biome_type.dart';

/// Gameplay affinity is independent from a Court's artwork and terrain name.
/// Physical habitats and project-canon supernatural conditions can therefore
/// coexist on one zone without inventing new visual biomes.
enum AffinityType {
  village,
  forest,
  clearing,
  coast,
  water,
  mountain,
  cavern,
  enchanted,
  urban,
  wetland,
  volcanic,
}

extension BiomeAffinityType on BiomeType {
  AffinityType get affinityType=>switch(this){
    BiomeType.village=>AffinityType.village,
    BiomeType.forest=>AffinityType.forest,
    BiomeType.clearing=>AffinityType.clearing,
    BiomeType.coast=>AffinityType.coast,
    BiomeType.water=>AffinityType.water,
  };
}

extension LegacyAffinityBiome on AffinityType {
  BiomeType? get legacyBiomeType=>switch(this){
    AffinityType.village=>BiomeType.village,
    AffinityType.forest=>BiomeType.forest,
    AffinityType.clearing=>BiomeType.clearing,
    AffinityType.coast=>BiomeType.coast,
    AffinityType.water=>BiomeType.water,
    AffinityType.mountain ||
    AffinityType.cavern ||
    AffinityType.enchanted=>null,
    AffinityType.urban ||
    AffinityType.wetland ||
    AffinityType.volcanic=>null,
  };
}
