/// 반딧불 하나의 초기 위치·속도 시드.
class FireflySeed {
  const FireflySeed({
    required this.x,
    required this.y,
    required this.phase,
    required this.speed,
    required this.size,
  });

  final double x;
  final double y;
  final double phase;
  final double speed;
  final double size;
}
