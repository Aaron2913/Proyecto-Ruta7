import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macara_movilidad/core/theme/app_colors.dart';
import 'package:macara_movilidad/core/theme/app_icon_sizes.dart';
import 'package:macara_movilidad/core/theme/app_text_styles.dart';
import 'package:macara_movilidad/core/theme/app_theme.dart';

void main() {
  test('light and dark themes preserve the palette with matching surfaces', () {
    expect(AppTheme.light.colorScheme.primary, AppColors.green);
    expect(AppTheme.light.colorScheme.surface, AppColors.white);
    expect(AppTheme.dark.colorScheme.primary, AppColors.darkGreen);
    expect(AppTheme.dark.colorScheme.surface, AppColors.darkSurface);
    expect(AppTheme.dark.colorScheme.onSurface, AppColors.darkText);
  });

  testWidgets('text styles follow the active theme and icon targets are 48dp',
      (tester) async {
    TextStyle? bodyStyle;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Builder(
          builder: (context) {
            bodyStyle = AppTextStyles.body(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(bodyStyle?.color, AppColors.darkText);
    expect(
      AppTheme.dark.iconButtonTheme.style!.minimumSize!.resolve({}),
      const Size.square(AppIconSizes.touchTarget),
    );
  });
}
