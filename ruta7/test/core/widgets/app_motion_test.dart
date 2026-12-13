import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macara_movilidad/core/theme/app_motion.dart';
import 'package:macara_movilidad/core/widgets/app_press_scale.dart';
import 'package:macara_movilidad/core/widgets/app_search_pulse.dart';

void main() {
  testWidgets('reduced motion removes duration from motion tokens',
      (tester) async {
    Duration? duration;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Builder(
          builder: (context) {
            duration = AppMotion.durationFor(context, AppMotion.pageTransition);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(duration, Duration.zero);
  });

  testWidgets('press scale responds to pointer state', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: AppPressScale(
              child: ColoredBox(
                color: Colors.green,
                child: SizedBox(width: 100, height: 48),
              ),
            ),
          ),
        ),
      ),
    );

    final gesture =
        await tester.startGesture(tester.getCenter(find.byType(AppPressScale)));
    await tester.pump(AppMotion.press);
    expect(
      tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale,
      AppMotion.pressedScale,
    );

    await gesture.up();
    await tester.pump(AppMotion.press);
    expect(
      tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale,
      1,
    );
  });

  testWidgets('press scale stays neutral with reduced motion', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Center(
            child: AppPressScale(
              child: ColoredBox(
                color: Colors.green,
                child: SizedBox(width: 100, height: 48),
              ),
            ),
          ),
        ),
      ),
    );

    final gesture =
        await tester.startGesture(tester.getCenter(find.byType(AppPressScale)));
    await tester.pump();

    expect(
      tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale,
      1,
    );
    await gesture.up();
  });

  testWidgets('search pulse becomes static when reduced motion is enabled',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: AppSearchPulse(color: Colors.green),
        ),
      ),
    );

    expect(find.byIcon(Icons.location_searching_rounded), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AppSearchPulse),
        matching: find.byType(AnimatedBuilder),
      ),
      findsNothing,
    );
  });
}
