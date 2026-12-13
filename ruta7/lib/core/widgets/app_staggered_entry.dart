import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_motion.dart';

class AppStaggeredEntry extends StatefulWidget {
  const AppStaggeredEntry({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.pulse = false,
  });

  final Widget child;
  final Duration delay;
  final bool pulse;

  @override
  State<AppStaggeredEntry> createState() => _AppStaggeredEntryState();
}

class _AppStaggeredEntryState extends State<AppStaggeredEntry>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _delayTimer;
  bool _scheduled = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.medium,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.duration = AppMotion.durationFor(context, AppMotion.medium);

    if (MediaQuery.of(context).disableAnimations) {
      _delayTimer?.cancel();
      _controller.value = 1;
    } else if (!_scheduled) {
      _scheduled = true;
      if (widget.delay == Duration.zero) {
        _controller.forward();
      } else {
        _delayTimer = Timer(widget.delay, () {
          if (mounted) _controller.forward();
        });
      }
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(
      parent: _controller,
      curve: AppMotion.easeOut,
    );
    final child = widget.pulse
        ? ScaleTransition(
            scale: TweenSequence<double>([
              TweenSequenceItem(
                tween: Tween(begin: 0.98, end: 1.02),
                weight: 60,
              ),
              TweenSequenceItem(
                tween: Tween(begin: 1.02, end: 1),
                weight: 40,
              ),
            ]).animate(curved),
            child: widget.child,
          )
        : widget.child;

    return FadeTransition(
      opacity: _controller,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.02),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}
