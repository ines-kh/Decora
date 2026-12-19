import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/waves.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: WavesBackground(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('assets/images/room_art.png', width: 290)
                  .animate()
                  .scale(begin: const Offset(0.6, 0.6), duration: 700.ms, curve: Curves.easeOutBack)
                  .fadeIn(duration: 500.ms),
              const Text(
                'Decora',
                style: TextStyle(color: AppColors.night, fontSize: 46, fontWeight: FontWeight.w800, height: 1.1),
              ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.3),
              const Text(
                '3D Room Planner',
                style: TextStyle(color: AppColors.night, fontSize: 17, fontWeight: FontWeight.w500),
              ).animate().fadeIn(delay: 450.ms),
              const SizedBox(height: 36),
              const SizedBox(
                width: 34,
                height: 34,
                child: CircularProgressIndicator(strokeWidth: 3.5, color: AppColors.primary),
              ).animate().fadeIn(delay: 700.ms),
              const SizedBox(height: 28),
              const Text(
                'Design Your Dream Space',
                style: TextStyle(color: AppColors.night, fontSize: 14),
              ).animate().fadeIn(delay: 800.ms),
            ],
          ),
        ),
      ),
    );
  }
}
