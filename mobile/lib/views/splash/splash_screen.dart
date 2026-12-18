import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.background, Color(0xFFF3E6DC)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const DecoraLogo(size: 110)
                  .animate()
                  .scale(begin: const Offset(0.6, 0.6), duration: 700.ms, curve: Curves.easeOutBack)
                  .fadeIn(duration: 500.ms)
                  .then()
                  .shimmer(duration: 900.ms, color: Colors.white54),
              const SizedBox(height: 8),
              Text(
                'Ta déco, imaginée et organisée',
                style: TextStyle(color: Colors.grey.shade700),
              ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.4),
              const SizedBox(height: 40),
              const SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ).animate().fadeIn(delay: 900.ms),
            ],
          ),
        ),
      ),
    );
  }
}
