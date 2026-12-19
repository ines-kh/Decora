import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';

/// En-tête du profil : grande vague orange, photo ronde et nom.
class ProfileHeader extends StatelessWidget {
  final String name;
  final String email;
  final String? photoUrl;
  final String initials;
  final bool google;
  final bool uploading;
  final VoidCallback? onMenu;
  final VoidCallback onSettings;
  final VoidCallback onPhoto;
  final VoidCallback onName;

  const ProfileHeader({
    super.key,
    required this.name,
    required this.email,
    required this.photoUrl,
    required this.initials,
    required this.google,
    required this.uploading,
    required this.onMenu,
    required this.onSettings,
    required this.onPhoto,
    required this.onName,
  });

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    Widget round(IconData icon, String tooltip, VoidCallback onTap) => IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      icon: Icon(icon, color: Colors.white),
      style: IconButton.styleFrom(backgroundColor: Colors.white.withValues(alpha: 0.22)),
    );

    return Stack(
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: top + 150,
          child: const CustomPaint(painter: _HeaderWave()),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(16, top + 10, 16, 0),
          child: Column(
            children: [
              Row(
                children: [
                  if (onMenu != null) round(Icons.menu_rounded, 'Menu', onMenu!),
                  const Spacer(),
                  round(Icons.settings_outlined, 'Réglages', onSettings),
                ],
              ),
              Stack(
                children: [
                  Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 18)],
                    ),
                    child: UserAvatar(photoUrl: photoUrl, initials: initials, radius: 56),
                  ),
                  if (uploading)
                    const Positioned.fill(
                      child: CircleAvatar(
                        backgroundColor: Colors.black45,
                        child: CircularProgressIndicator(color: Colors.white),
                      ),
                    ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Material(
                      color: AppColors.primary,
                      shape: const CircleBorder(side: BorderSide(color: Colors.white, width: 3)),
                      child: IconButton(
                        tooltip: 'Changer la photo',
                        icon: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 19),
                        onPressed: uploading ? null : onPhoto,
                      ),
                    ),
                  ),
                ],
              ).animate().scale(curve: Curves.easeOutBack, duration: 500.ms),
              const SizedBox(height: 10),
              InkWell(
                onTap: onName,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.edit_rounded, color: AppColors.primary, size: 16),
                    ],
                  ),
                ),
              ),
              Text(email, style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.verified_rounded, color: AppColors.primary, size: 15),
                  const SizedBox(width: 4),
                  Text(
                    google ? 'Compte Google' : 'Email vérifié',
                    style: const TextStyle(color: AppColors.primaryDark, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeaderWave extends CustomPainter {
  const _HeaderWave();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawPath(
      Path()
        ..lineTo(0, h * 0.86)
        ..cubicTo(w * 0.3, h * 1.12, w * 0.65, h * 0.55, w, h * 0.8)
        ..lineTo(w, 0)
        ..close(),
      Paint()..color = const Color(0xFFFFD0A0),
    );
    canvas.drawPath(
      Path()
        ..lineTo(0, h * 0.7)
        ..cubicTo(w * 0.3, h * 1.02, w * 0.65, h * 0.45, w, h * 0.66)
        ..lineTo(w, 0)
        ..close(),
      Paint()..shader = AppGradients.hero.createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_HeaderWave old) => false;
}

/// Petite carte chiffre (pièces, favoris, étoiles).
class ProfileStat extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final VoidCallback? onTap;
  const ProfileStat({super.key, required this.icon, required this.value, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    elevation: 2,
    shadowColor: AppColors.primary.withValues(alpha: 0.25),
    borderRadius: BorderRadius.circular(20),
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary, size: 26),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 11.5)),
          ],
        ),
      ),
    ),
  );
}

/// « Mon budget total » ; un appui montre la répartition par pièce.
class BudgetCard extends StatelessWidget {
  final String total;
  final VoidCallback onTap;
  const BudgetCard({super.key, required this.total, required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    elevation: 2,
    shadowColor: AppColors.primary.withValues(alpha: 0.25),
    borderRadius: BorderRadius.circular(22),
    child: ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      onTap: onTap,
      leading: const Icon(Icons.account_balance_wallet_rounded, color: AppColors.primary, size: 34),
      title: const Text('Mon budget total', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      subtitle: Text(
        total,
        style: const TextStyle(color: AppColors.primary, fontSize: 19, fontWeight: FontWeight.w800),
      ),
      trailing: const Icon(Icons.trending_up_rounded, color: AppColors.primary),
    ),
  );
}
