import 'package:flutter/material.dart';

/// 현재 위치 돌의 금빛 테두리가 살짝 숨 쉬듯 보이도록 한다.
class JourneyCurrentStonePulse extends StatefulWidget {
  const JourneyCurrentStonePulse({
    super.key,
    required this.child,
    required this.enabled,
  });

  final Widget child;
  final bool enabled;

  @override
  State<JourneyCurrentStonePulse> createState() =>
      _JourneyCurrentStonePulseState();
}

class _JourneyCurrentStonePulseState extends State<JourneyCurrentStonePulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    if (widget.enabled) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant JourneyCurrentStonePulse oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!widget.enabled && _controller.isAnimating) {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final scale = 1.0 + (_controller.value * 0.04);
        return Transform.scale(scale: scale, child: child);
      },
      child: widget.child,
    );
  }
}
