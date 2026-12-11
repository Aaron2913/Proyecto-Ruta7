import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppTextStyles {
  static const headline = TextStyle(
    color: AppColors.text,
    fontSize: 24,
    fontWeight: FontWeight.w900,
  );

  static const title = TextStyle(
    color: AppColors.text,
    fontSize: 18,
    fontWeight: FontWeight.w800,
  );

  static const body = TextStyle(
    color: AppColors.text,
    fontSize: 14,
    height: 1.4,
  );

  static const muted = TextStyle(
    color: AppColors.muted,
    fontSize: 13,
    height: 1.4,
  );

  static const button = TextStyle(
    color: AppColors.white,
    fontSize: 15,
    fontWeight: FontWeight.w700,
  );
}
