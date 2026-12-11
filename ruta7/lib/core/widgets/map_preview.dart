import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class MapPreview extends StatelessWidget {
  const MapPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _MapPreviewPainter(),
      child: const SizedBox.expand(),
    );
  }
}

class _MapPreviewPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final background = Paint()..color = AppColors.mapBackground;
    canvas.drawRect(Offset.zero & size, background);

    final parkPaint = Paint()..color = const Color(0xFFD6E8D2);
    final parks = [
      Rect.fromLTWH(size.width * .05, size.height * .13, size.width * .23, size.height * .19),
      Rect.fromLTWH(size.width * .70, size.height * .12, size.width * .22, size.height * .20),
      Rect.fromLTWH(size.width * .08, size.height * .66, size.width * .22, size.height * .20),
      Rect.fromLTWH(size.width * .72, size.height * .68, size.width * .20, size.height * .17),
    ];
    for (final rect in parks) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(13)),
        parkPaint,
      );
    }

    final waterPaint = Paint()
      ..color = AppColors.mapWater
      ..style = PaintingStyle.stroke
      ..strokeWidth = 13
      ..strokeCap = StrokeCap.round;
    final river = Path()
      ..moveTo(size.width * .90, 0)
      ..cubicTo(
        size.width * .76, size.height * .22,
        size.width * .96, size.height * .42,
        size.width * .75, size.height * .61,
      )
      ..cubicTo(
        size.width * .58, size.height * .77,
        size.width * .68, size.height * .89,
        size.width * .53, size.height,
      );
    canvas.drawPath(river, waterPaint);

    final roadBorder = Paint()
      ..color = AppColors.mapRoadBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 22
      ..strokeCap = StrokeCap.round;
    final road = Paint()
      ..color = AppColors.mapRoad
      ..style = PaintingStyle.stroke
      ..strokeWidth = 17
      ..strokeCap = StrokeCap.round;

    final roads = <Path>[
      Path()
        ..moveTo(-20, size.height * .35)
        ..cubicTo(size.width * .28, size.height * .28, size.width * .65, size.height * .42, size.width + 20, size.height * .29),
      Path()
        ..moveTo(-20, size.height * .73)
        ..cubicTo(size.width * .32, size.height * .60, size.width * .62, size.height * .78, size.width + 20, size.height * .66),
      Path()
        ..moveTo(size.width * .34, -20)
        ..cubicTo(size.width * .42, size.height * .30, size.width * .28, size.height * .67, size.width * .40, size.height + 20),
      Path()
        ..moveTo(size.width * .66, -20)
        ..cubicTo(size.width * .56, size.height * .30, size.width * .79, size.height * .70, size.width * .69, size.height + 20),
    ];

    for (final path in roads) {
      canvas.drawPath(path, roadBorder);
      canvas.drawPath(path, road);
    }

    final minorRoad = Paint()
      ..color = AppColors.mapRoad
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8;
    canvas.drawLine(
      Offset(size.width * .05, size.height * .51),
      Offset(size.width * .95, size.height * .47),
      minorRoad,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
