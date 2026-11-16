import 'dula_zone.dart';

class DulaLocation {
  const DulaLocation({
    required this.id,
    required this.name,
    required this.region,
    required this.zones,
  });

  final String id;
  final String name;
  final String region;
  final List<DulaZone> zones;
}
