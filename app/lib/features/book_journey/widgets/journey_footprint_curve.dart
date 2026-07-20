import 'dart:math' as math;
import 'dart:ui';

/// 두 돌 사이를 잇는 구불구불 베지어 경로와 발자국 샘플 좌표.
class JourneyFootprintCurve {
  const JourneyFootprintCurve({
    required this.start,
    required this.end,
  });

  final Offset start;
  final Offset end;

  /// 좌우로 살짝 휘는 3차 베지어 제어점.
  Offset get control1 {
    final midY = (start.dy + end.dy) / 2;
    final sway = (end.dx - start.dx).abs() * 0.55 + 36;
    final direction = end.dx >= start.dx ? 1.0 : -1.0;
    return Offset(start.dx + sway * direction * 0.35, midY + 20);
  }

  Offset get control2 {
    final midY = (start.dy + end.dy) / 2;
    final sway = (end.dx - start.dx).abs() * 0.55 + 36;
    final direction = end.dx >= start.dx ? 1.0 : -1.0;
    return Offset(end.dx - sway * direction * 0.35, midY - 20);
  }

  /// [t] 0~1 위치의 점.
  Offset pointAt(double t) {
    final u = 1 - t;
    return Offset(
      u * u * u * start.dx +
          3 * u * u * t * control1.dx +
          3 * u * t * t * control2.dx +
          t * t * t * end.dx,
      u * u * u * start.dy +
          3 * u * u * t * control1.dy +
          3 * u * t * t * control2.dy +
          t * t * t * end.dy,
    );
  }

  /// 경로를 따라 발자국 [count]개를 찍을 좌표.
  List<Offset> samplePoints(int count) {
    return List.generate(count, (i) {
      final t = (i + 1) / (count + 1);
      return pointAt(t);
    });
  }

  /// 경로 접선 각도(라디안).
  double tangentAt(double t) {
    final u = 1 - t;
    final dx = 3 * u * u * (control1.dx - start.dx) +
        6 * u * t * (control2.dx - control1.dx) +
        3 * t * t * (end.dx - control2.dx);
    final dy = 3 * u * u * (control1.dy - start.dy) +
        6 * u * t * (control2.dy - control1.dy) +
        3 * t * t * (end.dy - control2.dy);
    return math.atan2(dy, dx);
  }
}
