import '../enums/biome_type.dart';
import '../enums/zone_position.dart';

class DulaZone {
  const DulaZone({
    required this.position,
    required this.biome,
    required this.label,
  });

  final ZonePosition position;
  final BiomeType biome;
  final String label;
}
