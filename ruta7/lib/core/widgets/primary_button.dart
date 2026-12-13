import 'package:flutter/material.dart';

import 'app_haptics.dart';
import 'app_press_scale.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return AppPressScale(
      enabled: onPressed != null,
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: onPressed == null
              ? null
              : () {
                  AppHaptics.lightImpact();
                  onPressed!();
                },
          icon: Icon(icon ?? Icons.arrow_forward_rounded, size: 19),
          label: Text(label),
        ),
      ),
    );
  }
}
