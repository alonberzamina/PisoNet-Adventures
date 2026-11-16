import '../core/enums/biome_type.dart';
import '../core/enums/zone_position.dart';
import '../core/models/dula_zone.dart';
import '../core/models/location.dart';

const siquijorCourt01 = DulaLocation(
  id: 'siquijor_court_01',
  name: 'Siquijor',
  region: 'Central Visayas',
  zones: [
    DulaZone(position: ZonePosition.homeA, biome: BiomeType.village, label: 'HOME A'),
    DulaZone(position: ZonePosition.nearA, biome: BiomeType.forest, label: 'NEAR A'),
    DulaZone(position: ZonePosition.center, biome: BiomeType.clearing, label: 'CENTER'),
    DulaZone(position: ZonePosition.nearB, biome: BiomeType.coast, label: 'NEAR B'),
    DulaZone(position: ZonePosition.homeB, biome: BiomeType.water, label: 'HOME B'),
  ],
);
