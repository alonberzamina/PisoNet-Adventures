class DulaPlayer {
  const DulaPlayer({
    required this.id,
    required this.name,
    this.life = 5,
    this.charge = 3,
  });

  final String id;
  final String name;
  final int life;
  final int charge;
}
