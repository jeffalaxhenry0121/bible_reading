import 'package:bible_reading_app/core/theme/app_theme.dart';
import 'package:bible_reading_app/features/book_journey/widgets/journey_footprint_curve.dart';
import 'package:flutter/material.dart';

/// 돌과 돌 사이 구불구불 발자국 애니메이션.
class JourneyFootprintPath extends StatefulWidget {
  const JourneyFootprintPath({
    super.key,
    required this.start,
    required this.end,
    required this.pathIndex,
  });

  final Offset start;
  final Offset end;
  final int pathIndex;

  @override
  State<JourneyFootprintPath> createState() => _JourneyFootprintPathState();
}

class _JourneyFootprintPathState extends State<JourneyFootprintPath>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  static const int _footCount = 6;

  @override
  void initState() {
    super.initState();
    // 경로마다 살짝 시차를 둬 전체 여정이 살아 있게 보이게 한다.
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 2200 + widget.pathIndex * 180),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curve = JourneyFootprintCurve(start: widget.start, end: widget.end);
    final points = curve.samplePoints(_footCount);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Stack(
          children: [
            for (var i = 0; i < points.length; i++)
              _buildFootprint(
                curve: curve,
                index: i,
                position: points[i],
              ),
          ],
        );
      },
    );
  }

  Widget _buildFootprint({
    required JourneyFootprintCurve curve,
    required int index,
    required Offset position,
  }) {
    final t = (index + 1) / (_footCount + 1);
    final angle = curve.tangentAt(t) + 1.5708;
    // 진행 파동: 앞쪽 발자국이 먼저 밝아졌다가 뒤로 흘러간다.
    final wave = (_controller.value + index / _footCount) % 1.0;
    final opacity = 0.25 + 0.55 * (1 - (wave - 0.5).abs() * 2).clamp(0.0, 1.0);
    final isLeft = index.isEven;

    return Positioned(
      left: position.dx - 10,
      top: position.dy - 12,
      child: Opacity(
        opacity: opacity,
        child: Transform.rotate(
          angle: angle + (isLeft ? -0.2 : 0.2),
          child: Transform.translate(
            offset: Offset(isLeft ? -5 : 5, 0),
            child: Icon(
              Icons.directions_walk,
              size: 18,
              color: JourneyColors.footprint.withValues(alpha: 0.85),
            ),
          ),
        ),
      ),
    );
  }
}
