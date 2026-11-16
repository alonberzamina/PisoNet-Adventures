import '../../../../core/enums/biome_type.dart';
import '../../../../core/enums/affinity_type.dart';

/// B2.61 reusable Court data model.
///
/// Battle position is intentionally separate from biome/terrain identity so
/// gameplay systems can ask positional questions (HOME/NEAR/CENTER) without
/// hard-coding a particular Court's artwork or affinity terrain.
enum CourtZonePosition { homeA, nearA, center, nearB, homeB }

enum CourtBiome { village, forest, clearing, coast, water, riceFields, cemetery }

enum CourtTerrainTag { village, forest, clearing, coast, water, ocean, aquatic, mountain, cavern, enchanted, urban, wetland, riceFields, cemetery }

enum CourtAffinity { village, forest, clearing, coast, water, mountain, cavern, enchanted, urban, wetland, volcanic }

extension CourtAffinityBiome on CourtAffinity {
  AffinityType get affinityType=>switch(this){
    CourtAffinity.village=>AffinityType.village,
    CourtAffinity.forest=>AffinityType.forest,
    CourtAffinity.clearing=>AffinityType.clearing,
    CourtAffinity.coast=>AffinityType.coast,
    CourtAffinity.water=>AffinityType.water,
    CourtAffinity.mountain=>AffinityType.mountain,
    CourtAffinity.cavern=>AffinityType.cavern,
    CourtAffinity.enchanted=>AffinityType.enchanted,
    CourtAffinity.urban=>AffinityType.urban,
    CourtAffinity.wetland=>AffinityType.wetland,
    CourtAffinity.volcanic=>AffinityType.volcanic,
  };
  BiomeType get biomeType=>switch(this){
    CourtAffinity.village=>BiomeType.village,
    CourtAffinity.forest=>BiomeType.forest,
    CourtAffinity.clearing=>BiomeType.clearing,
    CourtAffinity.coast=>BiomeType.coast,
    CourtAffinity.water=>BiomeType.water,
    CourtAffinity.mountain=>BiomeType.forest,
    CourtAffinity.cavern=>BiomeType.clearing,
    CourtAffinity.enchanted=>BiomeType.clearing,
    CourtAffinity.urban=>BiomeType.village,
    CourtAffinity.wetland=>BiomeType.water,
    CourtAffinity.volcanic=>BiomeType.clearing,
  };
}

enum CourtCategory { realWorld, mythological, hidden }

class CourtEnvironmentRules {
  const CourtEnvironmentRules({this.neutral=true,this.modifierIds=const <String>[]});
  final bool neutral;
  final List<String> modifierIds;
}

class CourtZoneDefinition {
  const CourtZoneDefinition({
    required this.id,
    required this.position,
    required this.label,
    required this.biome,
    required this.affinity,
    this.affinities=const <AffinityType>{},
    required this.terrainTags,
    this.environmentLabel,
    required this.visualVariant,
    this.playableHexCount = 6,
  });

  final String id;
  final CourtZonePosition position;
  final String label;
  final CourtBiome biome;
  final CourtAffinity affinity;
  /// Empty preserves the approved single-affinity Courts. New Courts may add
  /// compatible affinities while [affinity] remains the primary legacy value.
  final Set<AffinityType> affinities;
  Set<AffinityType> get effectiveAffinities=>
      affinities.isEmpty?<AffinityType>{affinity.affinityType}:affinities;
  final Set<CourtTerrainTag> terrainTags;
  /// Court-specific visual name. Gameplay continues to use [biome] and
  /// [terrainTags], keeping location flavour separate from rules.
  final String? environmentLabel;
  final String visualVariant;
  final int playableHexCount;
}

class CourtDefinition {
  const CourtDefinition({
    required this.id,
    required this.name,
    required this.location,
    required this.zones,
    required this.region,
    required this.category,
    required this.shortLore,
    required this.visualProfileId,
    this.musicId='siquijor_battle',
    this.ambientSoundId='court_ambient_default',
    this.environmentRules=const CourtEnvironmentRules(),
    this.availableInDula=true,
    this.availableInSuroy=false,
    this.initiallyUnlocked=true,
    this.hiddenLocation=false,
    this.entryRequirementIds=const <String>[],
    this.storyNodeIds=const <String>[],
    this.encounterIds=const <String>[],
    this.productionReady=false,
    this.developmentOnly=false,
    this.usesHexEngagement=false,
    this.mapAsset,
  });

  final String id;
  final String name;
  final String location;
  final List<CourtZoneDefinition> zones;
  final String region;
  final CourtCategory category;
  final String shortLore;
  final String visualProfileId;
  final String musicId;
  final String ambientSoundId;
  final CourtEnvironmentRules environmentRules;
  final bool availableInDula;
  final bool availableInSuroy;
  final bool initiallyUnlocked;
  final bool hiddenLocation;
  final List<String> entryRequirementIds;
  final List<String> storyNodeIds;
  final List<String> encounterIds;
  final bool productionReady;
  final bool developmentOnly;
  final bool usesHexEngagement;
  final String? mapAsset;

  CourtZoneDefinition zoneAt(int index) => zones[index];
  int get playableHexCount => zones.fold(0, (sum, zone) => sum + zone.playableHexCount);
}

class CourtRegistry {
  CourtRegistry._();

  static const siquijorCourt01 = CourtDefinition(
    id: 'siquijor_01',
    name: 'Court 01',
    location: 'Siquijor',
    region:'Central Visayas',
    category:CourtCategory.realWorld,
    shortLore:'One of the first places where Being Coins, old stories, and the hidden world are revealed as connected.',
    visualProfileId:'siquijor_visual_v1',
    availableInSuroy:true,
    productionReady:true,
    zones: <CourtZoneDefinition>[
      CourtZoneDefinition(id:'siquijor_01.home_a',position:CourtZonePosition.homeA,label:'HOME A',biome:CourtBiome.village,affinity:CourtAffinity.village,terrainTags:{CourtTerrainTag.village},visualVariant:'island_village'),
      CourtZoneDefinition(id:'siquijor_01.near_a',position:CourtZonePosition.nearA,label:'NEAR A',biome:CourtBiome.forest,affinity:CourtAffinity.forest,terrainTags:{CourtTerrainTag.forest},visualVariant:'tropical_forest'),
      CourtZoneDefinition(id:'siquijor_01.center',position:CourtZonePosition.center,label:'CENTER',biome:CourtBiome.clearing,affinity:CourtAffinity.clearing,terrainTags:{CourtTerrainTag.clearing},visualVariant:'healing_clearing'),
      CourtZoneDefinition(id:'siquijor_01.near_b',position:CourtZonePosition.nearB,label:'NEAR B',biome:CourtBiome.coast,affinity:CourtAffinity.coast,terrainTags:{CourtTerrainTag.coast,CourtTerrainTag.aquatic},visualVariant:'limestone_coast'),
      CourtZoneDefinition(id:'siquijor_01.home_b',position:CourtZonePosition.homeB,label:'HOME B',biome:CourtBiome.water,affinity:CourtAffinity.water,terrainTags:{CourtTerrainTag.water,CourtTerrainTag.ocean,CourtTerrainTag.aquatic},visualVariant:'reef_ocean'),
    ],
  );

  static const davaoCourt02 = CourtDefinition(
    id: 'davao_02',
    name: 'Court 02',
    location: 'Davao',
    region:'Davao Region',
    category:CourtCategory.realWorld,
    shortLore:'A journey from living lowland forest through a foothill settlement, sacred lake, geothermal clearing, and ancient upper forest.',
    visualProfileId:'davao_visual_v1',
    availableInSuroy:true,
    productionReady:true,
    zones: <CourtZoneDefinition>[
      CourtZoneDefinition(
        id:'davao_02.home_a',
        position:CourtZonePosition.homeA,
        label:'HOME A',
        biome:CourtBiome.forest,
        affinity:CourtAffinity.forest,
        terrainTags:{CourtTerrainTag.forest},
        environmentLabel:'TROPICAL RAINFOREST',
        visualVariant:'tropical_rainforest',
      ),
      CourtZoneDefinition(
        id:'davao_02.near_a',
        position:CourtZonePosition.nearA,
        label:'NEAR A',
        biome:CourtBiome.village,
        affinity:CourtAffinity.village,
        terrainTags:{CourtTerrainTag.village},
        environmentLabel:'MOUNTAIN SETTLEMENT',
        visualVariant:'mountain_settlement',
      ),
      CourtZoneDefinition(
        id:'davao_02.center',
        position:CourtZonePosition.center,
        label:'CENTER',
        biome:CourtBiome.water,
        affinity:CourtAffinity.water,
        terrainTags:{CourtTerrainTag.water,CourtTerrainTag.aquatic},
        environmentLabel:'MOUNTAIN LAKE',
        visualVariant:'freshwater_lake',
      ),
      CourtZoneDefinition(
        id:'davao_02.near_b',
        position:CourtZonePosition.nearB,
        label:'NEAR B',
        biome:CourtBiome.clearing,
        affinity:CourtAffinity.clearing,
        affinities:{AffinityType.clearing,AffinityType.volcanic},
        terrainTags:{CourtTerrainTag.clearing},
        environmentLabel:'VOLCANIC CLEARING',
        visualVariant:'volcanic_geyser_clearing',
      ),
      CourtZoneDefinition(
        id:'davao_02.home_b',
        position:CourtZonePosition.homeB,
        label:'HOME B',
        biome:CourtBiome.forest,
        affinity:CourtAffinity.forest,
        terrainTags:{CourtTerrainTag.forest},
        environmentLabel:'HIGH FOREST',
        visualVariant:'mossy_high_forest',
      ),
    ],
  );

  static const biringanCourt03 = CourtDefinition(
    id: 'biringan_03',
    name: 'Court 03',
    location: 'Biringan',
    region:'Samar — hidden-world project canon',
    category:CourtCategory.hidden,
    shortLore:'A hidden city reached only through an invitation, supernatural condition, wrong turn, or temporary opening.',
    visualProfileId:'biringan_visual_v1',
    availableInSuroy:true,
    initiallyUnlocked:false,
    hiddenLocation:true,
    entryRequirementIds:['story.biringan.invitation'],
    productionReady:true,
    zones: <CourtZoneDefinition>[
      CourtZoneDefinition(
        id:'biringan_03.home_a',
        position:CourtZonePosition.homeA,
        label:'HOME A',
        biome:CourtBiome.forest,
        affinity:CourtAffinity.forest,
        terrainTags:{CourtTerrainTag.forest},
        environmentLabel:'ANCIENT BALETE FOREST',
        visualVariant:'ancient_balete',
      ),
      CourtZoneDefinition(
        id:'biringan_03.near_a',
        position:CourtZonePosition.nearA,
        label:'NEAR A',
        biome:CourtBiome.village,
        affinity:CourtAffinity.village,
        terrainTags:{CourtTerrainTag.village},
        environmentLabel:'VANISHING ROAD',
        visualVariant:'vanishing_road',
      ),
      CourtZoneDefinition(
        id:'biringan_03.center',
        position:CourtZonePosition.center,
        label:'CENTER',
        biome:CourtBiome.clearing,
        affinity:CourtAffinity.clearing,
        terrainTags:{CourtTerrainTag.clearing},
        environmentLabel:'HIDDEN CITY',
        visualVariant:'hidden_city',
      ),
      CourtZoneDefinition(
        id:'biringan_03.near_b',
        position:CourtZonePosition.nearB,
        label:'NEAR B',
        biome:CourtBiome.water,
        affinity:CourtAffinity.water,
        terrainTags:{CourtTerrainTag.water,CourtTerrainTag.aquatic},
        environmentLabel:'MIRROR RIVER',
        visualVariant:'mirror_river',
      ),
      CourtZoneDefinition(
        id:'biringan_03.home_b',
        position:CourtZonePosition.homeB,
        label:'HOME B',
        biome:CourtBiome.cemetery,
        affinity:CourtAffinity.enchanted,
        affinities:{AffinityType.enchanted},
        terrainTags:{CourtTerrainTag.cemetery,CourtTerrainTag.enchanted},
        environmentLabel:'VANISHING CEMETERY',
        visualVariant:'vanishing_cemetery',
      ),
    ],
  );

  static const mountBanahawCourt04 = CourtDefinition(
    id:'mount_banahaw_04',
    name:'Court 04',
    location:'Mount Banahaw',
    region:'CALABARZON',
    category:CourtCategory.realWorld,
    shortLore:'A protected volcanic mountain and pilgrimage landscape. Enchanted spaces in this Court are invented PisoNet Adventures project canon, not claims about real shrines, springs, or living sacred practices.',
    visualProfileId:'banahaw_visual_v1',
    availableInSuroy:true,
    productionReady:true,
    zones:<CourtZoneDefinition>[
      CourtZoneDefinition(
        id:'mount_banahaw_04.home_a',position:CourtZonePosition.homeA,label:'HOME A',
        biome:CourtBiome.village,affinity:CourtAffinity.village,
        terrainTags:{CourtTerrainTag.village,CourtTerrainTag.mountain},
        environmentLabel:'PILGRIM FOOTHILL SETTLEMENT',visualVariant:'pilgrim_foothill_settlement',
      ),
      CourtZoneDefinition(
        id:'mount_banahaw_04.near_a',position:CourtZonePosition.nearA,label:'NEAR A',
        biome:CourtBiome.forest,affinity:CourtAffinity.forest,
        affinities:{AffinityType.forest,AffinityType.mountain},
        terrainTags:{CourtTerrainTag.forest,CourtTerrainTag.mountain},
        environmentLabel:'BANAHAW RAINFOREST',visualVariant:'banahaw_rainforest',
      ),
      CourtZoneDefinition(
        id:'mount_banahaw_04.center',position:CourtZonePosition.center,label:'CENTER',
        biome:CourtBiome.clearing,affinity:CourtAffinity.cavern,
        affinities:{AffinityType.cavern,AffinityType.mountain},
        terrainTags:{CourtTerrainTag.cavern,CourtTerrainTag.mountain},
        environmentLabel:'ECHOING MOUNTAIN CAVERN',visualVariant:'echoing_mountain_cavern',
      ),
      CourtZoneDefinition(
        id:'mount_banahaw_04.near_b',position:CourtZonePosition.nearB,label:'NEAR B',
        biome:CourtBiome.water,affinity:CourtAffinity.water,
        affinities:{AffinityType.water,AffinityType.enchanted},
        terrainTags:{CourtTerrainTag.water,CourtTerrainTag.mountain,CourtTerrainTag.enchanted},
        environmentLabel:'HIDDEN MOUNTAIN SPRING',visualVariant:'hidden_mountain_spring',
      ),
      CourtZoneDefinition(
        id:'mount_banahaw_04.home_b',position:CourtZonePosition.homeB,label:'HOME B',
        biome:CourtBiome.forest,affinity:CourtAffinity.forest,
        affinities:{AffinityType.forest,AffinityType.mountain,AffinityType.enchanted},
        terrainTags:{CourtTerrainTag.forest,CourtTerrainTag.mountain,CourtTerrainTag.enchanted},
        environmentLabel:'CLOUD-FOREST SUMMIT',visualVariant:'cloud_forest_summit',
      ),
    ],
  );

  static const baleteDriveCourt05 = CourtDefinition(
    id:'balete_drive_05',
    name:'Court 05',
    location:'Balete Drive',
    region:'New Manila, Quezon City',
    category:CourtCategory.realWorld,
    shortLore:'A real Quezon City road reimagined through a long-running and variably told urban legend. Apparitions and supernatural effects are PisoNet Adventures project canon, not claims that reported encounters are factual.',
    visualProfileId:'balete_drive_visual_v1',
    availableInSuroy:true,
    productionReady:true,
    zones:<CourtZoneDefinition>[
      CourtZoneDefinition(
        id:'balete_drive_05.home_a',position:CourtZonePosition.homeA,label:'HOME A',
        biome:CourtBiome.village,affinity:CourtAffinity.village,
        affinities:{AffinityType.urban,AffinityType.village},
        terrainTags:{CourtTerrainTag.urban,CourtTerrainTag.village},
        environmentLabel:'NEW MANILA RESIDENCES',visualVariant:'new_manila_residences',
      ),
      CourtZoneDefinition(
        id:'balete_drive_05.near_a',position:CourtZonePosition.nearA,label:'NEAR A',
        biome:CourtBiome.forest,affinity:CourtAffinity.forest,
        affinities:{AffinityType.urban,AffinityType.forest},
        terrainTags:{CourtTerrainTag.urban,CourtTerrainTag.forest},
        environmentLabel:'OLD BALETE CORRIDOR',visualVariant:'old_balete_corridor',
      ),
      CourtZoneDefinition(
        id:'balete_drive_05.center',position:CourtZonePosition.center,label:'CENTER',
        biome:CourtBiome.clearing,affinity:CourtAffinity.clearing,
        affinities:{AffinityType.urban,AffinityType.clearing},
        terrainTags:{CourtTerrainTag.urban,CourtTerrainTag.clearing},
        environmentLabel:'MIDNIGHT INTERSECTION',visualVariant:'midnight_intersection',
      ),
      CourtZoneDefinition(
        id:'balete_drive_05.near_b',position:CourtZonePosition.nearB,label:'NEAR B',
        biome:CourtBiome.village,affinity:CourtAffinity.enchanted,
        affinities:{AffinityType.urban,AffinityType.enchanted},
        terrainTags:{CourtTerrainTag.urban,CourtTerrainTag.enchanted},
        environmentLabel:'REARVIEW BEND',visualVariant:'rearview_bend',
      ),
      CourtZoneDefinition(
        id:'balete_drive_05.home_b',position:CourtZonePosition.homeB,label:'HOME B',
        biome:CourtBiome.village,affinity:CourtAffinity.village,
        affinities:{AffinityType.urban,AffinityType.village,AffinityType.enchanted},
        terrainTags:{CourtTerrainTag.urban,CourtTerrainTag.village,CourtTerrainTag.enchanted},
        environmentLabel:'VANISHING PASSENGER STOP',visualVariant:'vanishing_passenger_stop',
      ),
    ],
  );

  static const intramurosCourt06 = CourtDefinition(
    id:'intramuros_06',
    name:'Court 06',
    location:'Intramuros',
    region:'City of Manila, NCR',
    category:CourtCategory.realWorld,
    shortLore:'A tactical project-fiction arrangement inspired by the layered history of Maynila, the walled city, Fort Santiago, wartime destruction, restoration, and present-day community. Memorials, shrines, churches, and living religious heritage are never supernatural objects, traps, or destructible props.',
    visualProfileId:'intramuros_visual_v1',
    availableInSuroy:true,
    productionReady:true,
    zones:<CourtZoneDefinition>[
      CourtZoneDefinition(
        id:'intramuros_06.home_a',position:CourtZonePosition.homeA,label:'HOME A',
        biome:CourtBiome.village,affinity:CourtAffinity.village,
        affinities:{AffinityType.urban,AffinityType.village},
        terrainTags:{CourtTerrainTag.urban,CourtTerrainTag.village},
        environmentLabel:'PLAZA SAN LUIS QUARTER',visualVariant:'plaza_san_luis_quarter',
      ),
      CourtZoneDefinition(
        id:'intramuros_06.near_a',position:CourtZonePosition.nearA,label:'NEAR A',
        biome:CourtBiome.forest,affinity:CourtAffinity.forest,
        affinities:{AffinityType.urban,AffinityType.forest},
        terrainTags:{CourtTerrainTag.urban,CourtTerrainTag.forest},
        environmentLabel:'BALUARTE GARDEN',visualVariant:'baluarte_garden',
      ),
      CourtZoneDefinition(
        id:'intramuros_06.center',position:CourtZonePosition.center,label:'CENTER',
        biome:CourtBiome.clearing,affinity:CourtAffinity.clearing,
        affinities:{AffinityType.urban,AffinityType.clearing},
        terrainTags:{CourtTerrainTag.urban,CourtTerrainTag.clearing},
        environmentLabel:'PLAZA ROMA',visualVariant:'plaza_roma',
      ),
      CourtZoneDefinition(
        id:'intramuros_06.near_b',position:CourtZonePosition.nearB,label:'NEAR B',
        biome:CourtBiome.clearing,affinity:CourtAffinity.cavern,
        affinities:{AffinityType.urban,AffinityType.cavern},
        terrainTags:{CourtTerrainTag.urban,CourtTerrainTag.cavern},
        environmentLabel:'FORT SANTIAGO VAULTS',visualVariant:'fort_santiago_vaults',
      ),
      CourtZoneDefinition(
        id:'intramuros_06.home_b',position:CourtZonePosition.homeB,label:'HOME B',
        biome:CourtBiome.water,affinity:CourtAffinity.water,
        affinities:{AffinityType.urban,AffinityType.water},
        terrainTags:{CourtTerrainTag.urban,CourtTerrainTag.water},
        environmentLabel:'PASIG RIVER RAMPART',visualVariant:'pasig_river_rampart',
      ),
    ],
  );

  static const mountMakilingCourt07 = CourtDefinition(
    id:'mount_makiling_07',
    name:'Court 07',
    location:'Mount Makiling',
    region:'Laguna and Batangas, CALABARZON',
    category:CourtCategory.realWorld,
    shortLore:'A protected forest reserve represented through managed gardens, a forest stream, geothermal mudspring, montane rainforest, and a clouded summit. The Enchanted summit is restrained PisoNet Adventures project canon inspired by the Maria Makiling tradition, not a factual claim about the reserve. Plants and wildlife are never loot, traps, or destructible props, and play never encourages leaving marked trails or collecting from the forest.',
    visualProfileId:'mount_makiling_visual_v1',
    availableInSuroy:true,
    productionReady:true,
    zones:<CourtZoneDefinition>[
      CourtZoneDefinition(
        id:'mount_makiling_07.home_a',position:CourtZonePosition.homeA,label:'HOME A',
        biome:CourtBiome.village,affinity:CourtAffinity.village,
        affinities:{AffinityType.village,AffinityType.forest},
        terrainTags:{CourtTerrainTag.village,CourtTerrainTag.forest},
        environmentLabel:'MAKILING BOTANIC GARDENS',visualVariant:'makiling_botanic_gardens',
      ),
      CourtZoneDefinition(
        id:'mount_makiling_07.near_a',position:CourtZonePosition.nearA,label:'NEAR A',
        biome:CourtBiome.water,affinity:CourtAffinity.water,
        affinities:{AffinityType.water,AffinityType.forest},
        terrainTags:{CourtTerrainTag.water,CourtTerrainTag.forest,CourtTerrainTag.aquatic},
        environmentLabel:'FLATROCKS FOREST STREAM',visualVariant:'flatrocks_forest_stream',
      ),
      CourtZoneDefinition(
        id:'mount_makiling_07.center',position:CourtZonePosition.center,label:'CENTER',
        biome:CourtBiome.clearing,affinity:CourtAffinity.clearing,
        affinities:{AffinityType.clearing,AffinityType.mountain},
        terrainTags:{CourtTerrainTag.clearing,CourtTerrainTag.mountain},
        environmentLabel:'BOILING MUDSPRING',visualVariant:'boiling_mudspring',
      ),
      CourtZoneDefinition(
        id:'mount_makiling_07.near_b',position:CourtZonePosition.nearB,label:'NEAR B',
        biome:CourtBiome.forest,affinity:CourtAffinity.forest,
        affinities:{AffinityType.forest,AffinityType.mountain},
        terrainTags:{CourtTerrainTag.forest,CourtTerrainTag.mountain},
        environmentLabel:'LOWER MONTANE RAINFOREST',visualVariant:'lower_montane_rainforest',
      ),
      CourtZoneDefinition(
        id:'mount_makiling_07.home_b',position:CourtZonePosition.homeB,label:'HOME B',
        biome:CourtBiome.forest,affinity:CourtAffinity.mountain,
        affinities:{AffinityType.mountain,AffinityType.enchanted},
        terrainTags:{CourtTerrainTag.forest,CourtTerrainTag.mountain,CourtTerrainTag.enchanted},
        environmentLabel:'MOSSY SUMMIT',visualVariant:'mossy_summit',
      ),
    ],
  );

  static const panayCourt08 = CourtDefinition(
    id:'panay_08',
    name:'Court 08',
    location:'Panay',
    region:'Western Visayas',
    category:CourtCategory.realWorld,
    shortLore:'A composite traversal of Panay from an Antique highland settlement through Bugang headwaters, the Central Panay mountain range, Bulabog Putian limestone forest, and a clouded Madja-as ridge. The Enchanted ridge is original PisoNet Adventures project canon, not a factual claim about Mount Madja-as or a retelling of Hinilawod. Living traditions, named epic figures, cave formations, protected trees, and wildlife are never generic monsters, powers, loot, traps, or destructible scenery.',
    visualProfileId:'panay_visual_v1',
    availableInSuroy:true,
    productionReady:true,
    zones:<CourtZoneDefinition>[
      CourtZoneDefinition(
        id:'panay_08.home_a',position:CourtZonePosition.homeA,label:'HOME A',
        biome:CourtBiome.riceFields,affinity:CourtAffinity.village,
        affinities:{AffinityType.village,AffinityType.wetland,AffinityType.mountain},
        terrainTags:{CourtTerrainTag.riceFields,CourtTerrainTag.wetland,CourtTerrainTag.mountain},
        environmentLabel:'ANTIQUE HIGHLAND RICE FIELDS',visualVariant:'antique_highland_rice_fields',
      ),
      CourtZoneDefinition(
        id:'panay_08.near_a',position:CourtZonePosition.nearA,label:'NEAR A',
        biome:CourtBiome.water,affinity:CourtAffinity.water,
        affinities:{AffinityType.water,AffinityType.forest},
        terrainTags:{CourtTerrainTag.water,CourtTerrainTag.forest,CourtTerrainTag.aquatic},
        environmentLabel:'BUGANG RIVER HEADWATERS',visualVariant:'bugang_river_headwaters',
      ),
      CourtZoneDefinition(
        id:'panay_08.center',position:CourtZonePosition.center,label:'CENTER',
        biome:CourtBiome.clearing,affinity:CourtAffinity.clearing,
        affinities:{AffinityType.clearing,AffinityType.mountain},
        terrainTags:{CourtTerrainTag.clearing,CourtTerrainTag.mountain},
        environmentLabel:'CENTRAL PANAY MOUNTAIN PASS',visualVariant:'central_panay_mountain_pass',
      ),
      CourtZoneDefinition(
        id:'panay_08.near_b',position:CourtZonePosition.nearB,label:'NEAR B',
        biome:CourtBiome.forest,affinity:CourtAffinity.forest,
        affinities:{AffinityType.forest,AffinityType.cavern},
        terrainTags:{CourtTerrainTag.forest,CourtTerrainTag.cavern},
        environmentLabel:'BULABOG PUTIAN FOREST CAVERNS',visualVariant:'bulabog_putian_forest_caverns',
      ),
      CourtZoneDefinition(
        id:'panay_08.home_b',position:CourtZonePosition.homeB,label:'HOME B',
        biome:CourtBiome.forest,affinity:CourtAffinity.mountain,
        affinities:{AffinityType.mountain,AffinityType.enchanted},
        terrainTags:{CourtTerrainTag.forest,CourtTerrainTag.mountain,CourtTerrainTag.enchanted},
        environmentLabel:'MADJA-AS CLOUD RIDGE',visualVariant:'madja_as_cloud_ridge',
      ),
    ],
  );

  static const camiguinCourt09 = CourtDefinition(
    id:'camiguin_09',
    name:'Court 09',
    location:'Camiguin',
    region:'Northern Mindanao',
    category:CourtCategory.realWorld,
    shortLore:'A fictional tactical ascent across Camiguin from a Mambajao foothill settlement and volcanic shore through Katibawasan Falls to a Hibok-Hibok crater and Timpoong mossy forest. The Enchanted forest is restrained PisoNet Adventures project canon, not a factual claim about the protected natural monument. The Sunken Cemetery, Gui-ob ruins, watchtower, churches, memorials, archaeological sites, endemic wildlife, and protected vegetation are excluded from supernatural effects, combat targets, loot, traps, and destructible scenery. The Court never reenacts deadly eruptions, earthquakes, or community destruction.',
    visualProfileId:'camiguin_visual_v1',
    availableInSuroy:true,
    productionReady:true,
    zones:<CourtZoneDefinition>[
      CourtZoneDefinition(
        id:'camiguin_09.home_a',position:CourtZonePosition.homeA,label:'HOME A',
        biome:CourtBiome.village,affinity:CourtAffinity.village,
        affinities:{AffinityType.village,AffinityType.mountain},
        terrainTags:{CourtTerrainTag.village,CourtTerrainTag.mountain},
        environmentLabel:'MAMBAJAO FOOTHILL VILLAGE',visualVariant:'mambajao_foothill_village',
      ),
      CourtZoneDefinition(
        id:'camiguin_09.near_a',position:CourtZonePosition.nearA,label:'NEAR A',
        biome:CourtBiome.cemetery,affinity:CourtAffinity.enchanted,
        affinities:{AffinityType.enchanted,AffinityType.water},
        terrainTags:{CourtTerrainTag.cemetery,CourtTerrainTag.enchanted,CourtTerrainTag.water,CourtTerrainTag.aquatic},
        environmentLabel:'SUNKEN CEMETERY',visualVariant:'sunken_cemetery',
      ),
      CourtZoneDefinition(
        id:'camiguin_09.center',position:CourtZonePosition.center,label:'CENTER',
        biome:CourtBiome.water,affinity:CourtAffinity.water,
        affinities:{AffinityType.water,AffinityType.forest},
        terrainTags:{CourtTerrainTag.water,CourtTerrainTag.forest,CourtTerrainTag.aquatic},
        environmentLabel:'KATIBAWASAN FALLS',visualVariant:'katibawasan_falls',
      ),
      CourtZoneDefinition(
        id:'camiguin_09.near_b',position:CourtZonePosition.nearB,label:'NEAR B',
        biome:CourtBiome.clearing,affinity:CourtAffinity.clearing,
        affinities:{AffinityType.clearing,AffinityType.mountain,AffinityType.volcanic},
        terrainTags:{CourtTerrainTag.clearing,CourtTerrainTag.mountain},
        environmentLabel:'HIBOK-HIBOK CRATER',visualVariant:'hibok_hibok_crater',
      ),
      CourtZoneDefinition(
        id:'camiguin_09.home_b',position:CourtZonePosition.homeB,label:'HOME B',
        biome:CourtBiome.forest,affinity:CourtAffinity.forest,
        affinities:{AffinityType.forest,AffinityType.mountain,AffinityType.enchanted},
        terrainTags:{CourtTerrainTag.forest,CourtTerrainTag.mountain,CourtTerrainTag.enchanted},
        environmentLabel:'TIMPOONG MOSSY FOREST',visualVariant:'timpoong_mossy_forest',
      ),
    ],
  );

  static const baguioCordilleraCourt10 = CourtDefinition(
    id:'baguio_cordillera_10',
    name:'Court 10',
    location:'Baguio and the Cordillera',
    region:'Cordillera Administrative Region',
    category:CourtCategory.realWorld,
    shortLore:'A fictional geographic composite that climbs from a Chico headwater valley through an Apayao limestone cavern and Cordillera ridge pass, then crosses a Busol pine watershed before reaching a Baguio highland district. Living Indigenous beliefs, sacred landscapes, textiles, tattoos, ritual objects, burial practices, chants, dances, traditional houses, rice terraces, and community-owned designs are never fantasy terrain, generic decoration, powers, traps, loot, or destructible props. Cave formations, cave wildlife, watershed vegetation, and headwater ecosystems are protected scenery rather than targets.',
    visualProfileId:'baguio_cordillera_visual_v1',
    availableInSuroy:true,
    productionReady:true,
    zones:<CourtZoneDefinition>[
      CourtZoneDefinition(
        id:'baguio_cordillera_10.home_a',position:CourtZonePosition.homeA,label:'HOME A',
        biome:CourtBiome.riceFields,affinity:CourtAffinity.village,
        affinities:{AffinityType.village,AffinityType.wetland,AffinityType.mountain},
        terrainTags:{CourtTerrainTag.riceFields,CourtTerrainTag.wetland,CourtTerrainTag.mountain},
        environmentLabel:'CORDILLERA RICE TERRACES',visualVariant:'cordillera_rice_terraces',
      ),
      CourtZoneDefinition(
        id:'baguio_cordillera_10.near_a',position:CourtZonePosition.nearA,label:'NEAR A',
        biome:CourtBiome.clearing,affinity:CourtAffinity.cavern,
        affinities:{AffinityType.cavern,AffinityType.mountain},
        terrainTags:{CourtTerrainTag.cavern,CourtTerrainTag.mountain},
        environmentLabel:'APAYAO LIMESTONE CAVERN',visualVariant:'apayao_limestone_cavern',
      ),
      CourtZoneDefinition(
        id:'baguio_cordillera_10.center',position:CourtZonePosition.center,label:'CENTER',
        biome:CourtBiome.clearing,affinity:CourtAffinity.clearing,
        affinities:{AffinityType.clearing,AffinityType.mountain},
        terrainTags:{CourtTerrainTag.clearing,CourtTerrainTag.mountain},
        environmentLabel:'CORDILLERA RIDGE PASS',visualVariant:'cordillera_ridge_pass',
      ),
      CourtZoneDefinition(
        id:'baguio_cordillera_10.near_b',position:CourtZonePosition.nearB,label:'NEAR B',
        biome:CourtBiome.forest,affinity:CourtAffinity.forest,
        affinities:{AffinityType.forest,AffinityType.mountain},
        terrainTags:{CourtTerrainTag.forest,CourtTerrainTag.mountain},
        environmentLabel:'BUSOL PINE WATERSHED',visualVariant:'busol_pine_watershed',
      ),
      CourtZoneDefinition(
        id:'baguio_cordillera_10.home_b',position:CourtZonePosition.homeB,label:'HOME B',
        biome:CourtBiome.village,affinity:CourtAffinity.village,
        affinities:{AffinityType.urban,AffinityType.village},
        terrainTags:{CourtTerrainTag.urban,CourtTerrainTag.village},
        environmentLabel:'BAGUIO HIGHLAND DISTRICT',visualVariant:'baguio_highland_district',
      ),
    ],
  );

  static const palawanCourt11 = CourtDefinition(
    id:'palawan_11',
    name:'Court 11',
    location:'Palawan',
    region:'Mimaropa',
    category:CourtCategory.realWorld,
    shortLore:'A fictional geographic composite descending from a misty Palawan montane forest through lowland rainforest and an exposed limestone karst clearing, then following a subterranean river toward a mangrove estuary. It is not a literal travel route or a supernatural claim about any real place. The Puerto-Princesa Subterranean River, cave formations, cave fauna, forests, mangroves, waterways, and protected wildlife are scenery rather than targets, loot, traps, or destructible props. Tabon Cave, archaeological deposits, ancestral burials, human remains, artifacts, Indigenous sacred places, ancestral domains, beliefs, rituals, and community-owned designs are excluded from combat and fantasy treatment.',
    visualProfileId:'palawan_visual_v1',
    availableInSuroy:true,
    productionReady:true,
    zones:<CourtZoneDefinition>[
      CourtZoneDefinition(
        id:'palawan_11.home_a',position:CourtZonePosition.homeA,label:'HOME A',
        biome:CourtBiome.forest,affinity:CourtAffinity.mountain,
        affinities:{AffinityType.mountain,AffinityType.forest},
        terrainTags:{CourtTerrainTag.mountain,CourtTerrainTag.forest},
        environmentLabel:'MONTANE FOREST',visualVariant:'palawan_montane_forest',
      ),
      CourtZoneDefinition(
        id:'palawan_11.near_a',position:CourtZonePosition.nearA,label:'NEAR A',
        biome:CourtBiome.forest,affinity:CourtAffinity.forest,
        affinities:{AffinityType.forest},
        terrainTags:{CourtTerrainTag.forest},
        environmentLabel:'LOWLAND RAINFOREST',visualVariant:'palawan_lowland_rainforest',
      ),
      CourtZoneDefinition(
        id:'palawan_11.center',position:CourtZonePosition.center,label:'CENTER',
        biome:CourtBiome.clearing,affinity:CourtAffinity.clearing,
        affinities:{AffinityType.clearing,AffinityType.mountain},
        terrainTags:{CourtTerrainTag.clearing,CourtTerrainTag.mountain},
        environmentLabel:'LIMESTONE KARST CLEARING',visualVariant:'palawan_limestone_karst',
      ),
      CourtZoneDefinition(
        id:'palawan_11.near_b',position:CourtZonePosition.nearB,label:'NEAR B',
        biome:CourtBiome.water,affinity:CourtAffinity.cavern,
        affinities:{AffinityType.cavern,AffinityType.water},
        terrainTags:{CourtTerrainTag.cavern,CourtTerrainTag.water,CourtTerrainTag.aquatic},
        environmentLabel:'SUBTERRANEAN RIVER CAVERN',visualVariant:'palawan_subterranean_river',
      ),
      CourtZoneDefinition(
        id:'palawan_11.home_b',position:CourtZonePosition.homeB,label:'HOME B',
        biome:CourtBiome.water,affinity:CourtAffinity.water,
        affinities:{AffinityType.water,AffinityType.forest},
        terrainTags:{CourtTerrainTag.water,CourtTerrainTag.forest,CourtTerrainTag.aquatic},
        environmentLabel:'MANGROVE ESTUARY',visualVariant:'palawan_mangrove_estuary',
      ),
    ],
  );

  static const agusanMarshCourt12 = CourtDefinition(
    id:'agusan_marsh_12',
    name:'Court 12',
    location:'Agusan Marsh',
    region:'Caraga',
    category:CourtCategory.realWorld,
    shortLore:'A fictional freshwater-wetland composite moving from a flooded kalanipawan forest through Caimpugan-inspired peat swamp and an open herbaceous floodplain, then into a bidirectional marsh creek and clear oxbow lake. It is not a literal route through the Agusan Marsh Wildlife Sanctuary. Protected wildlife, nests, eggs, fish, reptiles, endemic plants, peat, waterways, and conservation sites are scenery rather than targets, traps, loot, fuel, or destructible props. Manobo communities, floating homes, boats, beliefs, rituals, ancestral domains, and community-owned knowledge are excluded from fantasy treatment and battlefield decoration.',
    visualProfileId:'agusan_marsh_visual_v1',
    availableInSuroy:true,
    productionReady:true,
    zones:<CourtZoneDefinition>[
      CourtZoneDefinition(
        id:'agusan_marsh_12.home_a',position:CourtZonePosition.homeA,label:'HOME A',
        biome:CourtBiome.water,affinity:CourtAffinity.water,
        affinities:{AffinityType.water,AffinityType.wetland,AffinityType.forest},
        terrainTags:{CourtTerrainTag.water,CourtTerrainTag.aquatic,CourtTerrainTag.forest},
        environmentLabel:'KALANIPAWAN FLOODED FOREST',visualVariant:'kalanipawan_flooded_forest',
      ),
      CourtZoneDefinition(
        id:'agusan_marsh_12.near_a',position:CourtZonePosition.nearA,label:'NEAR A',
        biome:CourtBiome.water,affinity:CourtAffinity.wetland,
        affinities:{AffinityType.water,AffinityType.wetland},
        terrainTags:{CourtTerrainTag.water,CourtTerrainTag.aquatic},
        environmentLabel:'CAIMPUGAN PEAT SWAMP',visualVariant:'caimpugan_peat_swamp',
      ),
      CourtZoneDefinition(
        id:'agusan_marsh_12.center',position:CourtZonePosition.center,label:'CENTER',
        biome:CourtBiome.clearing,affinity:CourtAffinity.clearing,
        affinities:{AffinityType.clearing,AffinityType.wetland,AffinityType.water},
        terrainTags:{CourtTerrainTag.clearing,CourtTerrainTag.water,CourtTerrainTag.aquatic},
        environmentLabel:'HERBACEOUS FLOODPLAIN',visualVariant:'herbaceous_floodplain',
      ),
      CourtZoneDefinition(
        id:'agusan_marsh_12.near_b',position:CourtZonePosition.nearB,label:'NEAR B',
        biome:CourtBiome.water,affinity:CourtAffinity.water,
        affinities:{AffinityType.water,AffinityType.wetland},
        terrainTags:{CourtTerrainTag.water,CourtTerrainTag.aquatic},
        environmentLabel:'BIDIRECTIONAL MARSH CREEK',visualVariant:'bidirectional_marsh_creek',
      ),
      CourtZoneDefinition(
        id:'agusan_marsh_12.home_b',position:CourtZonePosition.homeB,label:'HOME B',
        biome:CourtBiome.water,affinity:CourtAffinity.water,
        affinities:{AffinityType.water,AffinityType.wetland},
        terrainTags:{CourtTerrainTag.water,CourtTerrainTag.aquatic},
        environmentLabel:'CLEAR OXBOW LAKE',visualVariant:'clear_oxbow_lake',
      ),
    ],
  );

  static const mayonAlbayCourt13 = CourtDefinition(
    id:'mayon_albay_13',name:'Court 13',location:'Mayon and Albay',region:'Bicol Region',
    category:CourtCategory.realWorld,
    shortLore:'A fictional geographic composite moving from the protected Masaraga watershed through an outer Mayon-view grassland and stylized basalt field, then into a lahar-fed river channel and Sumlang-inspired lake wetland. It is not an accessible route, hazard map, or safety guide. Permanent and Extended Danger Zones, active eruptions, evacuations, fatalities, damaged homes, displaced communities, Cagsawa Ruins, monitoring equipment, protected forests, wildlife, and waterways are excluded from spectacle, rewards, targets, loot, and destructible scenery. Daragang Magayon and living Bikol beliefs are not generic powers, monsters, or decoration.',
    visualProfileId:'mayon_albay_visual_v1',availableInSuroy:true,productionReady:true,
    zones:<CourtZoneDefinition>[
      CourtZoneDefinition(
        id:'mayon_albay_13.home_a',position:CourtZonePosition.homeA,label:'HOME A',
        biome:CourtBiome.forest,affinity:CourtAffinity.forest,
        affinities:{AffinityType.forest,AffinityType.mountain},
        terrainTags:{CourtTerrainTag.forest,CourtTerrainTag.mountain},
        environmentLabel:'MASARAGA WATERSHED FOREST',visualVariant:'masaraga_watershed_forest',
      ),
      CourtZoneDefinition(
        id:'mayon_albay_13.near_a',position:CourtZonePosition.nearA,label:'NEAR A',
        biome:CourtBiome.riceFields,affinity:CourtAffinity.village,
        affinities:{AffinityType.village,AffinityType.wetland},
        terrainTags:{CourtTerrainTag.riceFields,CourtTerrainTag.wetland},
        environmentLabel:'MAYON FOOTHILL RICE FIELDS',visualVariant:'mayon_foothill_rice_fields',
      ),
      CourtZoneDefinition(
        id:'mayon_albay_13.center',position:CourtZonePosition.center,label:'CENTER',
        biome:CourtBiome.clearing,affinity:CourtAffinity.volcanic,
        affinities:{AffinityType.volcanic,AffinityType.clearing,AffinityType.mountain},
        terrainTags:{CourtTerrainTag.clearing,CourtTerrainTag.mountain},
        environmentLabel:'MAYON BASALT LAVA FIELD',visualVariant:'mayon_basalt_lava_field',
      ),
      CourtZoneDefinition(
        id:'mayon_albay_13.near_b',position:CourtZonePosition.nearB,label:'NEAR B',
        biome:CourtBiome.water,affinity:CourtAffinity.volcanic,
        affinities:{AffinityType.volcanic,AffinityType.water},
        terrainTags:{CourtTerrainTag.water,CourtTerrainTag.aquatic},
        environmentLabel:'LAHAR RIVER CHANNEL',visualVariant:'lahar_river_channel',
      ),
      CourtZoneDefinition(
        id:'mayon_albay_13.home_b',position:CourtZonePosition.homeB,label:'HOME B',
        biome:CourtBiome.water,affinity:CourtAffinity.water,
        affinities:{AffinityType.water,AffinityType.wetland},
        terrainTags:{CourtTerrainTag.water,CourtTerrainTag.aquatic},
        environmentLabel:'SUMLANG LAKE WETLAND',visualVariant:'sumlang_lake_wetland',
      ),
    ],
  );

  static const cebuCourt14 = CourtDefinition(
    id:'cebu_14',name:'Court 14',location:'Cebu',region:'Central Visayas',
    category:CourtCategory.realWorld,
    shortLore:'A fictional geographic composite moving from a Bojo-inspired mangrove river and Kawasan-inspired river canyon through an original Cebu urban district, then into a Mantalongon highland ridge and Central Cebu protected forest. It is not a literal itinerary or canyoneering safety guide. Protected trees, cave and river formations, wildlife, nests, fish, whale sharks, sardine schools, heritage churches, archaeological materials, religious objects, burial sites, real settlements, and tourism facilities are non-target scenery and never loot or destructible props. Banig weaving, festivals, dialects, religious practices, and living community traditions are excluded from generic fantasy treatment.',
    visualProfileId:'cebu_visual_v1',availableInSuroy:true,productionReady:true,
    zones:<CourtZoneDefinition>[
      CourtZoneDefinition(
        id:'cebu_14.home_a',position:CourtZonePosition.homeA,label:'HOME A',
        biome:CourtBiome.water,affinity:CourtAffinity.water,
        affinities:{AffinityType.water,AffinityType.wetland,AffinityType.forest},
        terrainTags:{CourtTerrainTag.water,CourtTerrainTag.aquatic,CourtTerrainTag.forest},
        environmentLabel:'BOJO MANGROVE RIVER',visualVariant:'bojo_mangrove_river',
      ),
      CourtZoneDefinition(
        id:'cebu_14.near_a',position:CourtZonePosition.nearA,label:'NEAR A',
        biome:CourtBiome.water,affinity:CourtAffinity.water,
        affinities:{AffinityType.water,AffinityType.mountain},
        terrainTags:{CourtTerrainTag.water,CourtTerrainTag.aquatic,CourtTerrainTag.mountain},
        environmentLabel:'KAWASAN RIVER CANYON',visualVariant:'kawasan_river_canyon',
      ),
      CourtZoneDefinition(
        id:'cebu_14.center',position:CourtZonePosition.center,label:'CENTER',
        biome:CourtBiome.village,affinity:CourtAffinity.urban,
        affinities:{AffinityType.urban,AffinityType.village},
        terrainTags:{CourtTerrainTag.urban,CourtTerrainTag.village},
        environmentLabel:'CEBU URBAN DISTRICT',visualVariant:'cebu_urban_district',
      ),
      CourtZoneDefinition(
        id:'cebu_14.near_b',position:CourtZonePosition.nearB,label:'NEAR B',
        biome:CourtBiome.clearing,affinity:CourtAffinity.clearing,
        affinities:{AffinityType.clearing,AffinityType.mountain},
        terrainTags:{CourtTerrainTag.clearing,CourtTerrainTag.mountain},
        environmentLabel:'MANTALONGON HIGHLAND RIDGE',visualVariant:'mantalongon_highland_ridge',
      ),
      CourtZoneDefinition(
        id:'cebu_14.home_b',position:CourtZonePosition.homeB,label:'HOME B',
        biome:CourtBiome.forest,affinity:CourtAffinity.forest,
        affinities:{AffinityType.forest,AffinityType.mountain},
        terrainTags:{CourtTerrainTag.forest,CourtTerrainTag.mountain},
        environmentLabel:'CENTRAL CEBU PROTECTED FOREST',visualVariant:'central_cebu_protected_forest',
      ),
    ],
  );

  static const siquijorHexCourt15 = CourtDefinition(
    id:'siquijor_hex_15',name:'Court 15',location:'Siquijor',region:'Central Visayas',
    category:CourtCategory.realWorld,
    shortLore:'An experimental Siquijor battlefield where movement, engagement, and attacks resolve from exact hex positions.',
    visualProfileId:'siquijor_visual_v1',
    developmentOnly:true,usesHexEngagement:true,
    mapAsset:'assets/courts/approved_siquijor_map_v2.png',
    zones:<CourtZoneDefinition>[
      CourtZoneDefinition(id:'siquijor_hex_15.home_a',position:CourtZonePosition.homeA,label:'HOME A',biome:CourtBiome.village,affinity:CourtAffinity.village,terrainTags:{CourtTerrainTag.village},environmentLabel:'VILLAGE',visualVariant:'siquijor_v2_village'),
      CourtZoneDefinition(id:'siquijor_hex_15.near_a',position:CourtZonePosition.nearA,label:'NEAR A',biome:CourtBiome.forest,affinity:CourtAffinity.forest,terrainTags:{CourtTerrainTag.forest},environmentLabel:'FOREST',visualVariant:'siquijor_v2_forest'),
      CourtZoneDefinition(id:'siquijor_hex_15.center',position:CourtZonePosition.center,label:'CENTER',biome:CourtBiome.clearing,affinity:CourtAffinity.clearing,terrainTags:{CourtTerrainTag.clearing},environmentLabel:'CLEARING',visualVariant:'siquijor_v2_clearing'),
      CourtZoneDefinition(id:'siquijor_hex_15.near_b',position:CourtZonePosition.nearB,label:'NEAR B',biome:CourtBiome.coast,affinity:CourtAffinity.coast,terrainTags:{CourtTerrainTag.coast,CourtTerrainTag.aquatic},environmentLabel:'COAST',visualVariant:'siquijor_v2_coast'),
      CourtZoneDefinition(id:'siquijor_hex_15.home_b',position:CourtZonePosition.homeB,label:'HOME B',biome:CourtBiome.water,affinity:CourtAffinity.water,terrainTags:{CourtTerrainTag.water,CourtTerrainTag.ocean,CourtTerrainTag.aquatic},environmentLabel:'WATER',visualVariant:'siquijor_v2_water'),
    ],
  );


  /// Court 16 â€” new Davao Region exact-hex Court.
  ///
  /// Court 15 remains the gameplay foundation. The five zone definitions below
  /// preserve canonical Court ordering/metadata only; the approved scattered
  /// 30-hex authority lives in Court16DavaoHexMatrix and is wired in M3.
  static const davaoRegionCourt16 = CourtDefinition(
    id:'court_16_davao_region',
    name:'Court 16',
    location:'Davao Region',
    region:'Davao Region',
    category:CourtCategory.realWorld,
    shortLore:'A new exact-hex Davao battlefield rising through lowland forest, foothill settlement, mountain lake, geothermal clearing, and cool high forest.',
    visualProfileId:'davao_visual_v1',
    availableInSuroy:false,
    productionReady:false,
    developmentOnly:true,
    usesHexEngagement:true,
    mapAsset:'assets/courts/davao_region_court_16.png',
    zones:<CourtZoneDefinition>[
      CourtZoneDefinition(
        id:'court_16_davao_region.home_a',
        position:CourtZonePosition.homeA,
        label:'HOME A',
        biome:CourtBiome.forest,
        affinity:CourtAffinity.forest,
        terrainTags:{CourtTerrainTag.forest},
        environmentLabel:'LOWLAND FOREST',
        visualVariant:'court16_lowland_forest',
      ),
      CourtZoneDefinition(
        id:'court_16_davao_region.near_a',
        position:CourtZonePosition.nearA,
        label:'NEAR A',
        biome:CourtBiome.village,
        affinity:CourtAffinity.village,
        terrainTags:{CourtTerrainTag.village},
        environmentLabel:'FOOTHILL VILLAGE',
        visualVariant:'court16_foothill_village',
      ),
      CourtZoneDefinition(
        id:'court_16_davao_region.center',
        position:CourtZonePosition.center,
        label:'CENTER',
        biome:CourtBiome.water,
        affinity:CourtAffinity.water,
        terrainTags:{CourtTerrainTag.water,CourtTerrainTag.aquatic},
        environmentLabel:'MOUNTAIN LAKE',
        visualVariant:'court16_mountain_lake',
      ),
      CourtZoneDefinition(
        id:'court_16_davao_region.near_b',
        position:CourtZonePosition.nearB,
        label:'NEAR B',
        biome:CourtBiome.clearing,
        affinity:CourtAffinity.clearing,
        affinities:{AffinityType.clearing,AffinityType.volcanic},
        terrainTags:{CourtTerrainTag.clearing},
        environmentLabel:'VOLCANIC CLEARING',
        visualVariant:'court16_volcanic_clearing',
      ),
      CourtZoneDefinition(
        id:'court_16_davao_region.home_b',
        position:CourtZonePosition.homeB,
        label:'HOME B',
        biome:CourtBiome.forest,
        affinity:CourtAffinity.forest,
        terrainTags:{CourtTerrainTag.forest},
        environmentLabel:'HIGH FOREST',
        visualVariant:'court16_high_forest',
      ),
    ],
  );
  static const biringanHexCourt17 = CourtDefinition(
    id:'court_17_biringan',
    name:'Court 17',
    location:'Biringan',
    region:'Samar - hidden-world project canon',
    category:CourtCategory.hidden,
    shortLore:'An exact-hex Biringan battlefield passing from Ancient Balete Forest through a Vanishing Road and Hidden City to the Mirror River and Vanishing Cemetery.',
    visualProfileId:'biringan_visual_v1',
    availableInDula:true,
    availableInSuroy:false,
    initiallyUnlocked:false,
    hiddenLocation:true,
    entryRequirementIds:['story.biringan.invitation'],
    productionReady:true,
    developmentOnly:false,
    usesHexEngagement:true,
    mapAsset:'assets/courts/biringan_court_17.png',
    zones:<CourtZoneDefinition>[
      CourtZoneDefinition(
        id:'court_17_biringan.home_a',
        position:CourtZonePosition.homeA,
        label:'HOME A',
        biome:CourtBiome.forest,
        affinity:CourtAffinity.forest,
        affinities:{AffinityType.forest},
        terrainTags:{CourtTerrainTag.forest,CourtTerrainTag.enchanted},
        environmentLabel:'ANCIENT BALETE FOREST',
        visualVariant:'ancient_balete',
      ),
      CourtZoneDefinition(
        id:'court_17_biringan.near_a',
        position:CourtZonePosition.nearA,
        label:'NEAR A',
        biome:CourtBiome.village,
        affinity:CourtAffinity.village,
        affinities:{AffinityType.village},
        terrainTags:{CourtTerrainTag.village,CourtTerrainTag.enchanted},
        environmentLabel:'VANISHING ROAD',
        visualVariant:'vanishing_road',
      ),
      CourtZoneDefinition(
        id:'court_17_biringan.center',
        position:CourtZonePosition.center,
        label:'CENTER',
        biome:CourtBiome.clearing,
        affinity:CourtAffinity.clearing,
        affinities:{AffinityType.clearing},
        terrainTags:{CourtTerrainTag.clearing,CourtTerrainTag.enchanted,CourtTerrainTag.urban},
        environmentLabel:'HIDDEN CITY',
        visualVariant:'hidden_city',
      ),
      CourtZoneDefinition(
        id:'court_17_biringan.near_b',
        position:CourtZonePosition.nearB,
        label:'NEAR B',
        biome:CourtBiome.water,
        affinity:CourtAffinity.water,
        affinities:{AffinityType.water},
        terrainTags:{CourtTerrainTag.water,CourtTerrainTag.aquatic,CourtTerrainTag.enchanted},
        environmentLabel:'MIRROR RIVER',
        visualVariant:'mirror_river',
      ),
      CourtZoneDefinition(
        id:'court_17_biringan.home_b',
        position:CourtZonePosition.homeB,
        label:'HOME B',
        biome:CourtBiome.cemetery,
        affinity:CourtAffinity.enchanted,
        affinities:{AffinityType.enchanted},
        terrainTags:{CourtTerrainTag.cemetery,CourtTerrainTag.enchanted},
        environmentLabel:'VANISHING CEMETERY',
        visualVariant:'vanishing_cemetery',
      ),
    ],
  );
  static const courts = <CourtDefinition>[siquijorCourt01,davaoCourt02,biringanCourt03,mountBanahawCourt04,baleteDriveCourt05,intramurosCourt06,mountMakilingCourt07,panayCourt08,camiguinCourt09,baguioCordilleraCourt10,palawanCourt11,agusanMarshCourt12,mayonAlbayCourt13,cebuCourt14];
  static const devCourts = <CourtDefinition>[...courts,siquijorHexCourt15,davaoRegionCourt16,biringanHexCourt17];
  static const defaultCourtId = 'siquijor_01';

  static CourtDefinition byId(String id) => devCourts.firstWhere(
    (court) => court.id == id,
    orElse: () => siquijorCourt01,
  );
}
