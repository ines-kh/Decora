import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Fond crème avec de grandes vagues orange en haut à droite et en bas (style Decora).
class WavesBackground extends StatelessWidget {
  final Widget child;
  const WavesBackground({super.key, required this.child});

  @override
  // Le fond occupe toujours tout l'écran, même si le contenu est court.
  Widget build(BuildContext context) => SizedBox.expand(
    child: ColoredBox(
      color: AppColors.background,
      child: CustomPaint(painter: const _WavesPainter(), child: child),
    ),
  );
}

class _WavesPainter extends CustomPainter {
  const _WavesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    void wave(Path path, List<Color> colors) =>
        canvas.drawPath(path, Paint()..shader = LinearGradient(colors: colors).createShader(Offset.zero & size));

    // en haut à droite
    wave(
      Path()
        ..moveTo(w * 0.42, 0)
        ..cubicTo(w * 0.55, h * 0.10, w * 0.95, h * 0.06, w, h * 0.26)
        ..lineTo(w, 0)
        ..close(),
      [AppColors.orange.withValues(alpha: 0.30), AppColors.orange.withValues(alpha: 0.45)],
    );
    wave(
      Path()
        ..moveTo(w * 0.66, 0)
        ..cubicTo(w * 0.66, h * 0.09, w * 0.96, h * 0.05, w, h * 0.16)
        ..lineTo(w, 0)
        ..close(),
      [AppColors.orange, AppColors.primary],
    );
    // en bas
    wave(
      Path()
        ..moveTo(0, h * 0.84)
        ..cubicTo(w * 0.30, h * 0.78, w * 0.50, h * 0.99, w, h * 0.86)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close(),
      [AppColors.orange.withValues(alpha: 0.16), AppColors.orange.withValues(alpha: 0.38)],
    );
    wave(
      Path()
        ..moveTo(w * 0.40, h)
        ..cubicTo(w * 0.62, h * 0.93, w * 0.86, h * 0.99, w, h * 0.92)
        ..lineTo(w, h)
        ..close(),
      [AppColors.orange.withValues(alpha: 0.75), AppColors.primary.withValues(alpha: 0.8)],
    );
  }

  @override
  bool shouldRepaint(covariant _WavesPainter oldDelegate) => false;
}
