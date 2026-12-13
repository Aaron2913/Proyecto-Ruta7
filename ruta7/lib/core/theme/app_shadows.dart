import 'package:flutter/material.dart';

abstract final class AppShadows {
  static const List<BoxShadow> none = [];

  static List<BoxShadow> soft(BuildContext context) =>
      _shadow(context, alpha: 0.06, blur: 8, offsetY: 2);

  static List<BoxShadow> card(BuildContext context) =>
      _shadow(context, alpha: 0.08, blur: 12, offsetY: 4);

  static List<BoxShadow> sheet(BuildContext context) =>
      _shadow(context, alpha: 0.1, blur: 20, offsetY: 8);

  static List<BoxShadow> floating(BuildContext context) =>
      _shadow(context, alpha: 0.12, blur: 24, offsetY: 10);

  static List<BoxShadow> _shadow(
    BuildContext context, {
    required double alpha,
    required double blur,
    required double offsetY,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final darkMode = Theme.of(context).brightness == Brightness.dark;
    final effectiveAlpha = darkMode ? alpha / 2 : alpha;

    return [
      BoxShadow(
        color: colorScheme.shadow.withValues(alpha: effectiveAlpha),
        blurRadius: blur,
        offset: Offset(0, offsetY),
      ),
    ];
  }
}
