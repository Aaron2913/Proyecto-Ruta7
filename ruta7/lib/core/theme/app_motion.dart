import 'package:flutter/material.dart';

abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration base = Duration(milliseconds: 220);
  static const Duration medium = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 450);
  static const Duration press = Duration(milliseconds: 120);
  static const Duration pageTransition = Duration(milliseconds: 280);
  static const Duration shake = Duration(milliseconds: 300);
  static const Duration searchPulse = Duration(seconds: 2);
  static const Duration stagger = Duration(milliseconds: 50);

  static const Curve easeOut = Curves.easeOutCubic;
  static const Curve easeInOut = Curves.easeInOutCubic;
  static const double pressedScale = 0.97;

  static Duration durationFor(BuildContext context, Duration duration) =>
      MediaQuery.of(context).disableAnimations ? Duration.zero : duration;
}
