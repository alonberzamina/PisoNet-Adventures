import 'court_definition.dart';

/// Rendering family selects an established visual language without scattering
/// location-id checks through the Court widget tree.
enum CourtVisualFamily { siquijor, davao, biringan, banahaw, baleteDrive, intramuros, mountMakiling, panay, camiguin, baguioCordillera, palawan, agusanMarsh, mayonAlbay, cebu }

enum CourtAmbientEffectType {
  jumpingFish,
  geyser,
  driftingMist,
  pulsingLights,
  swayingVines,
  waterRipples,
  phantomFade,
}

class CourtAmbientEffectDefinition {
  const CourtAmbientEffectDefinition({
    required this.type,
    required this.zone,
    this.enabled=true,
    this.x=.5,
    this.y=.5,
    this.scale=1,
    this.opacity=1,
    this.speed=1,
    this.randomizedInterval=false,
    this.reducedMotionSafe=true,
  });

  final CourtAmbientEffectType type;
  final CourtZonePosition zone;
  final bool enabled;
  final double x;
  final double y;
  final double scale;
  final double opacity;
  final double speed;
  final bool randomizedInterval;
  final bool reducedMotionSafe;
}

class CourtVisualProfile {
  const CourtVisualProfile({
    required this.id,
    required this.family,
    required this.paletteId,
    required this.effects,
  });

  final String id;
  final CourtVisualFamily family;
  final String paletteId;
  final List<CourtAmbientEffectDefinition> effects;

  bool hasEffect(CourtAmbientEffectType type,{CourtZonePosition? zone}) =>
      effects.any((effect)=>effect.enabled && effect.type==type && (zone==null || effect.zone==zone));
}

class CourtVisualRegistry {
  CourtVisualRegistry._();

  static const siquijor = CourtVisualProfile(
    id:'siquijor_visual_v1',
    family:CourtVisualFamily.siquijor,
    paletteId:'siquijor_mystic_island',
    effects:[
      CourtAmbientEffectDefinition(
        type:CourtAmbientEffectType.jumpingFish,
        zone:CourtZonePosition.homeB,
        x:.50,y:.71,speed:1,
      ),
    ],
  );

  static const davao = CourtVisualProfile(
    id:'davao_visual_v1',
    family:CourtVisualFamily.davao,
    paletteId:'davao_mount_apo_foothills',
    effects:[
      CourtAmbientEffectDefinition(
        type:CourtAmbientEffectType.waterRipples,
        zone:CourtZonePosition.center,
      ),
      CourtAmbientEffectDefinition(
        type:CourtAmbientEffectType.geyser,
        zone:CourtZonePosition.nearB,
      ),
      CourtAmbientEffectDefinition(
        type:CourtAmbientEffectType.driftingMist,
        zone:CourtZonePosition.homeB,
        opacity:.45,speed:.65,
      ),
    ],
  );

  static const biringan = CourtVisualProfile(
    id:'biringan_visual_v1',
    family:CourtVisualFamily.biringan,
    paletteId:'biringan_hidden_city',
    effects:[
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.swayingVines,zone:CourtZonePosition.homeA,speed:.75),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.driftingMist,zone:CourtZonePosition.nearA,speed:.70),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.pulsingLights,zone:CourtZonePosition.center,speed:.65),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.waterRipples,zone:CourtZonePosition.nearB,speed:.80),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.phantomFade,zone:CourtZonePosition.homeB,speed:.60),
    ],
  );

  static const banahaw = CourtVisualProfile(
    id:'banahaw_visual_v1',
    family:CourtVisualFamily.banahaw,
    paletteId:'banahaw_mountain_cloud_forest',
    effects:[
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.pulsingLights,zone:CourtZonePosition.homeA,speed:.55,opacity:.45),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.swayingVines,zone:CourtZonePosition.nearA,speed:.65),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.driftingMist,zone:CourtZonePosition.center,speed:.45,opacity:.40),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.waterRipples,zone:CourtZonePosition.nearB,speed:.70),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.driftingMist,zone:CourtZonePosition.homeB,speed:.38,opacity:.55),
    ],
  );

  static const baleteDrive = CourtVisualProfile(
    id:'balete_drive_visual_v1',
    family:CourtVisualFamily.baleteDrive,
    paletteId:'balete_drive_rainy_midnight',
    effects:[
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.pulsingLights,zone:CourtZonePosition.homeA,speed:.45,opacity:.40),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.swayingVines,zone:CourtZonePosition.nearA,speed:.55),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.pulsingLights,zone:CourtZonePosition.center,speed:.60,opacity:.35),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.waterRipples,zone:CourtZonePosition.nearB,speed:.65,opacity:.45),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.phantomFade,zone:CourtZonePosition.homeB,speed:.45,opacity:.50),
    ],
  );

  static const intramuros = CourtVisualProfile(
    id:'intramuros_visual_v1',
    family:CourtVisualFamily.intramuros,
    paletteId:'intramuros_adobe_stone',
    effects:[
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.pulsingLights,zone:CourtZonePosition.homeA,speed:.40,opacity:.30),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.swayingVines,zone:CourtZonePosition.nearA,speed:.45,opacity:.45),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.waterRipples,zone:CourtZonePosition.center,speed:.55,opacity:.28),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.driftingMist,zone:CourtZonePosition.nearB,speed:.35,opacity:.24),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.waterRipples,zone:CourtZonePosition.homeB,speed:.60,opacity:.42),
    ],
  );

  static const mountMakiling = CourtVisualProfile(
    id:'mount_makiling_visual_v1',
    family:CourtVisualFamily.mountMakiling,
    paletteId:'mount_makiling_ecological_gradient',
    effects:[
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.pulsingLights,zone:CourtZonePosition.homeA,speed:.38,opacity:.24),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.waterRipples,zone:CourtZonePosition.nearA,speed:.72,opacity:.55),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.geyser,zone:CourtZonePosition.center,speed:.55,opacity:.45),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.swayingVines,zone:CourtZonePosition.nearB,speed:.48,opacity:.52),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.driftingMist,zone:CourtZonePosition.homeB,speed:.30,opacity:.58),
    ],
  );

  static const panay = CourtVisualProfile(
    id:'panay_visual_v1',
    family:CourtVisualFamily.panay,
    paletteId:'panay_highland_river_limestone',
    effects:[
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.pulsingLights,zone:CourtZonePosition.homeA,speed:.38,opacity:.28),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.waterRipples,zone:CourtZonePosition.nearA,speed:.76,opacity:.58),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.swayingVines,zone:CourtZonePosition.center,speed:.58,opacity:.48),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.waterRipples,zone:CourtZonePosition.nearB,speed:.42,opacity:.38),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.driftingMist,zone:CourtZonePosition.homeB,speed:.28,opacity:.60),
    ],
  );

  static const camiguin = CourtVisualProfile(
    id:'camiguin_visual_v1',
    family:CourtVisualFamily.camiguin,
    paletteId:'camiguin_island_born_of_fire',
    effects:[
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.pulsingLights,zone:CourtZonePosition.homeA,speed:.38,opacity:.28),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.waterRipples,zone:CourtZonePosition.nearA,speed:.72,opacity:.52),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.waterRipples,zone:CourtZonePosition.center,speed:.82,opacity:.62),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.driftingMist,zone:CourtZonePosition.nearB,speed:.34,opacity:.40),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.driftingMist,zone:CourtZonePosition.homeB,speed:.26,opacity:.62),
    ],
  );

  static const baguioCordillera = CourtVisualProfile(
    id:'baguio_cordillera_visual_v1',
    family:CourtVisualFamily.baguioCordillera,
    paletteId:'baguio_cordillera_cold_highland',
    effects:[
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.waterRipples,zone:CourtZonePosition.homeA,speed:.68,opacity:.54),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.waterRipples,zone:CourtZonePosition.nearA,speed:.38,opacity:.36),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.swayingVines,zone:CourtZonePosition.center,speed:.62,opacity:.48),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.driftingMist,zone:CourtZonePosition.nearB,speed:.30,opacity:.56),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.pulsingLights,zone:CourtZonePosition.homeB,speed:.36,opacity:.30),
    ],
  );

  static const palawan = CourtVisualProfile(
    id:'palawan_visual_v1',
    family:CourtVisualFamily.palawan,
    paletteId:'palawan_mountain_to_estuary',
    effects:[
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.driftingMist,zone:CourtZonePosition.homeA,speed:.30,opacity:.54),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.swayingVines,zone:CourtZonePosition.nearA,speed:.52,opacity:.52),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.driftingMist,zone:CourtZonePosition.center,speed:.34,opacity:.34),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.waterRipples,zone:CourtZonePosition.nearB,speed:.58,opacity:.58),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.waterRipples,zone:CourtZonePosition.homeB,speed:.72,opacity:.64),
    ],
  );

  static const agusanMarsh = CourtVisualProfile(
    id:'agusan_marsh_visual_v1',
    family:CourtVisualFamily.agusanMarsh,
    paletteId:'agusan_freshwater_wetland',
    effects:[
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.waterRipples,zone:CourtZonePosition.homeA,speed:.48,opacity:.52),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.waterRipples,zone:CourtZonePosition.nearA,speed:.32,opacity:.38),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.swayingVines,zone:CourtZonePosition.center,speed:.46,opacity:.54),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.waterRipples,zone:CourtZonePosition.nearB,speed:.74,opacity:.62),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.waterRipples,zone:CourtZonePosition.homeB,speed:.58,opacity:.66),
    ],
  );

  static const mayonAlbay = CourtVisualProfile(
    id:'mayon_albay_visual_v1',family:CourtVisualFamily.mayonAlbay,
    paletteId:'mayon_albay_volcanic_watershed',
    effects:[
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.driftingMist,zone:CourtZonePosition.homeA,speed:.32,opacity:.48),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.swayingVines,zone:CourtZonePosition.nearA,speed:.58,opacity:.48),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.geyser,zone:CourtZonePosition.center,speed:.34,opacity:.30),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.waterRipples,zone:CourtZonePosition.nearB,speed:.74,opacity:.58),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.waterRipples,zone:CourtZonePosition.homeB,speed:.54,opacity:.64),
    ],
  );

  static const cebu = CourtVisualProfile(
    id:'cebu_visual_v1',family:CourtVisualFamily.cebu,
    paletteId:'cebu_river_city_highland',
    effects:[
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.waterRipples,zone:CourtZonePosition.homeA,speed:.54,opacity:.62),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.waterRipples,zone:CourtZonePosition.nearA,speed:.78,opacity:.66),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.pulsingLights,zone:CourtZonePosition.center,speed:.38,opacity:.28),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.swayingVines,zone:CourtZonePosition.nearB,speed:.62,opacity:.48),
      CourtAmbientEffectDefinition(type:CourtAmbientEffectType.driftingMist,zone:CourtZonePosition.homeB,speed:.30,opacity:.52),
    ],
  );

  static const profiles=<CourtVisualProfile>[siquijor,davao,biringan,banahaw,baleteDrive,intramuros,mountMakiling,panay,camiguin,baguioCordillera,palawan,agusanMarsh,mayonAlbay,cebu];

  static bool containsId(String id)=>profiles.any((profile)=>profile.id==id);

  static CourtVisualProfile byId(String id)=>profiles.firstWhere(
    (profile)=>profile.id==id,
    orElse:()=>siquijor,
  );
}
