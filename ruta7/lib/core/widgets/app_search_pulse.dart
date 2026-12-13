import 'package:flutter/material.dart';

import '../theme/app_motion.dart';

class AppSearchPulse extends StatefulWidget {
  const AppSearchPulse({
    super.key,
    required this.color,
    this.icon = Icons.location_searching_rounded,
    this.size = 42,
  });

  final Color color;
  final IconData icon;
  final double size;

  @override
  State<AppSearchPulse> createState() => _AppSearchPulseState();
}

class _AppSearchPulseState extends State<AppSearchPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    final halfCycle = Duration(
      milliseconds: AppMotion.searchPulse.inMilliseconds ~/ 2,
    );
    _controller = AnimationController(vsync: this, duration: halfCycle);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) {
      return Icon(widget.icon, color: widget.color, size: widget.size);
    }

    return SizedBox(
      width: widget.size + 16,
      height: widget.size + 16,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final progress = _controller.value;
          final scale = 0.8 + (0.4 * progress);
          final opacity = 0.24 * (1 - progress);
          return Stack(
            alignment: Alignment.center,
            children: [
              Opacity(
                opacity: opacity,
                child: Transform.scale(
                  scale: scale,
                  child: Container(
                    width: widget.size,
                    height: widget.size,
                    decoration: BoxDecoration(
                      color: widget.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
              child!,
            ],
          );
        },
        child: Icon(widget.icon, color: widget.color, size: widget.size),
      ),
    );
  }
}
