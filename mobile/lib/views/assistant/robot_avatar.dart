import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Petit robot décorateur dessiné pour l'écran d'accueil de l'assistant.
class RobotAvatar extends StatelessWidget {
  final double size;
  const RobotAvatar({super.key, this.size = 130});

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: const _RobotPainter());
}

class _RobotPainter extends CustomPainter {
  const _RobotPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);
    final white = Paint()..color = Colors.white;
    final orange = Paint()..color = AppColors.primary;
    final dark = Paint()..color = AppColors.night;
    RRect box(double x, double y, double w, double h, double r) =>
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r));

    canvas.drawCircle(const Offset(50, 52), 48, Paint()..color = AppColors.peach);
    // antenne
    canvas.drawRect(const Rect.fromLTWH(48.6, 9, 2.8, 12), orange);
    canvas.drawCircle(const Offset(50, 9), 4.5, orange);
    // corps et bras
    canvas.drawRRect(box(32, 62, 36, 28, 14), white);
    canvas.drawRRect(box(22, 66, 9, 20, 5), white);
    canvas.drawRRect(box(69, 66, 9, 20, 5), white);
    canvas.drawCircle(const Offset(50, 75), 5, orange);
    // tête, oreilles, écran
    canvas.drawCircle(const Offset(22, 40), 7, orange);
    canvas.drawCircle(const Offset(78, 40), 7, orange);
    canvas.drawRRect(box(23, 20, 54, 42, 20), white);
    canvas.drawRRect(box(30, 28, 40, 27, 12), dark);
    // yeux et sourire
    final glow = Paint()
      ..color = AppColors.orange
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3.2;
    canvas.drawArc(const Rect.fromLTWH(36, 35, 9, 9), 3.34, 2.75, false, glow);
    canvas.drawArc(const Rect.fromLTWH(55, 35, 9, 9), 3.34, 2.75, false, glow);
    canvas.drawArc(const Rect.fromLTWH(44, 40, 12, 9), 0.4, 2.35, false, glow..strokeWidth = 2.4);
  }

  @override
  bool shouldRepaint(_RobotPainter old) => false;
}
