import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/app_prefs.dart';
import '../../core/widgets/common_widgets.dart';
import '../../viewmodels/profile_viewmodel.dart';
import 'profile_actions.dart';

/// Paramètres : compte, contenus, informations et préférences.
class SettingsScreen extends StatelessWidget {
  final ProfileViewModel profile;
  final VoidCallback? onFavorites;
  const SettingsScreen({super.key, required this.profile, this.onFavorites});

  Future<void> _resetPassword(BuildContext context) async {
    final email = profile.user!.email;
    final ok = await confirmDialog(
      context,
      title: 'Changer le mot de passe ?',
      message: 'Un lien de réinitialisation sera envoyé à $email.',
      confirmLabel: 'Envoyer',
    );
    if (!ok) return;
    final sent = await profile.sendPasswordReset();
    if (context.mounted) {
      showAppSnack(context, sent ? 'Email envoyé à $email.' : profile.errorMessage!, error: !sent);
    }
  }

  Future<void> _logout(BuildContext context) async {
    final ok = await confirmDialog(
      context,
      title: 'Se déconnecter ?',
      message: 'Tu devras te reconnecter pour accéder à tes pièces.',
      confirmLabel: 'Déconnexion',
    );
    if (!ok || !context.mounted) return;
    // On revient à l'accueil d'abord, sinon cette page resterait devant l'écran de connexion.
    Navigator.of(context).popUntil((r) => r.isFirst);
    await profile.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final google = profile.user?.isGoogleAccount ?? false;
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: _Background())),
          ListView(
            padding: EdgeInsets.only(bottom: 24 + MediaQuery.paddingOf(context).bottom),
            children: [
              const _Header(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Section(
                      icon: Icons.person,
                      title: 'Compte',
                      rows: [
                        _Row(Icons.person_outline, 'Modifier mon nom', onTap: () => editProfileName(context, profile)),
                        _Row(
                          Icons.photo_camera_outlined,
                          'Changer ma photo',
                          onTap: () => changeProfilePhoto(context, profile),
                        ),
                        if (google)
                          const _Row(Icons.g_mobiledata_rounded, 'Connecté avec Google')
                        else
                          _Row(Icons.lock, 'Changer mon mot de passe', onTap: () => _resetPassword(context)),
                      ],
                    ),
                    if (onFavorites != null)
                      _Section(
                        icon: Icons.favorite_border,
                        title: 'Mes contenus',
                        rows: [_Row(Icons.favorite_border, 'Mes favoris', onTap: onFavorites)],
                      ),
                    _Section(
                      icon: Icons.info_outline,
                      title: 'À propos',
                      rows: [
                        _Row(
                          Icons.info_outline,
                          'Version de l\'application',
                          subtitle: '1.0',
                          onTap: () => showAboutDialog(
                            context: context,
                            applicationName: 'Decora',
                            applicationVersion: '1.0',
                            children: const [Text('Aménagez, personnalisez et visualisez vos pièces en 3D.')],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const _Card(
                      rows: [
                        _NotificationsRow(),
                        _ChoiceRow(
                          icon: Icons.language,
                          title: 'Langue',
                          leading: _FrenchFlag(),
                          value: 'Français',
                          upcoming: 'Autres langues : bientôt',
                        ),
                        _ThemeRow(),
                      ],
                    ),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      onPressed: () => _logout(context),
                      icon: const Icon(Icons.logout_rounded),
                      label: const Text('Se déconnecter'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.peach,
                        foregroundColor: AppColors.primary,
                        minimumSize: const Size.fromHeight(52),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Retour, grand titre et illustration (roue dentée dans un salon).
class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return LayoutBuilder(
      builder: (context, box) {
        final art = math.min(box.maxWidth * 0.43, 210.0);
        return SizedBox(
          height: top + 158,
          child: Stack(
            children: [
              Positioned(
                right: 0,
                top: top + 30,
                width: art,
                child: Image.asset(
                  'assets/images/settings_art.png',
                  fit: BoxFit.contain,
                  opacity: AlwaysStoppedAnimation(AppColors.dark ? 0.75 : 1),
                ),
              ),
              Positioned(
                left: 16,
                top: top + 12,
                child: Material(
                  color: AppColors.surface,
                  shape: const CircleBorder(),
                  elevation: 4,
                  shadowColor: AppColors.primary.withValues(alpha: 0.35),
                  child: IconButton(
                    tooltip: 'Retour',
                    onPressed: () => Navigator.maybePop(context),
                    icon: Icon(Icons.arrow_back, color: AppColors.night),
                  ),
                ),
              ),
              Positioned(
                left: box.maxWidth * 0.17,
                right: art - 14,
                top: top + 62,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      child: Text(
                        'Paramètres',
                        style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: AppColors.night),
                      ),
                    ),
                    Text(
                      'Personnalisez votre expérience avec Decora',
                      style: TextStyle(fontSize: 12.5, height: 1.3, color: AppColors.night.withValues(alpha: 0.7)),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: 30,
                      height: 3,
                      decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(3)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Onglet pêche avec son titre, posé sur une carte blanche.
class _Section extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<Widget> rows;
  const _Section({required this.icon, required this.title, required this.rows});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: 10),
      Container(
        padding: const EdgeInsets.fromLTRB(16, 8, 26, 8),
        decoration: BoxDecoration(
          color: AppColors.peach,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.primary, size: 22),
            const SizedBox(width: 10),
            Text(
              title,
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppColors.night),
            ),
          ],
        ),
      ),
      _Card(rows: rows),
    ],
  );
}

class _Card extends StatelessWidget {
  final List<Widget> rows;
  const _Card({required this.rows});

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    elevation: 2,
    shadowColor: AppColors.primary.withValues(alpha: 0.2),
    borderRadius: BorderRadius.circular(22),
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        for (final (i, row) in rows.indexed) ...[
          if (i > 0) Divider(height: 1, indent: 18, endIndent: 18, color: AppColors.peach),
          row,
        ],
      ],
    ),
  );
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  const _Row(this.icon, this.title, {this.subtitle, this.trailing, this.onTap});

  @override
  Widget build(BuildContext context) => ListTile(
    dense: true,
    onTap: onTap,
    contentPadding: const EdgeInsets.symmetric(horizontal: 18),
    leading: Icon(icon, color: AppColors.primary, size: 24),
    title: Text(title, style: TextStyle(fontSize: 14.5, color: AppColors.night)),
    subtitle: subtitle == null ? null : Text(subtitle!, style: TextStyle(fontSize: 12, color: AppColors.night)),
    trailing: trailing ?? (onTap == null ? null : Icon(Icons.chevron_right_rounded, color: AppColors.night)),
  );
}

class _NotificationsRow extends StatelessWidget {
  const _NotificationsRow();

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: AppPrefs.notifications,
    builder: (context, enabled, _) => _Row(
      Icons.notifications_none_rounded,
      'Notifications',
      trailing: Switch(
        value: enabled,
        activeThumbColor: Colors.white,
        activeTrackColor: AppColors.primary,
        onChanged: AppPrefs.setNotifications,
      ),
    ),
  );
}

/// Ligne avec liste déroulante ; une seule valeur est disponible pour le moment.
class _ChoiceRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget leading;
  final String value;
  final String upcoming;
  const _ChoiceRow({
    required this.icon,
    required this.title,
    required this.leading,
    required this.value,
    required this.upcoming,
  });

  @override
  Widget build(BuildContext context) => PopupMenuButton<String>(
    tooltip: title,
    position: PopupMenuPosition.under,
    offset: const Offset(1000, 0),
    itemBuilder: (_) => [
      CheckedPopupMenuItem(value: value, checked: true, child: Text(value)),
      PopupMenuItem(enabled: false, child: Text(upcoming)),
    ],
    child: _Row(
      icon,
      title,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          leading,
          const SizedBox(width: 8),
          Text(value, style: TextStyle(fontSize: 13.5, color: AppColors.night)),
          Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.night),
        ],
      ),
    ),
  );
}

/// Choix du thème clair ou sombre.
class _ThemeRow extends StatelessWidget {
  const _ThemeRow();

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: AppPrefs.darkTheme,
    builder: (context, dark, _) => PopupMenuButton<bool>(
      tooltip: 'Thème',
      position: PopupMenuPosition.under,
      offset: const Offset(1000, 0),
      onSelected: AppPrefs.setDarkTheme,
      itemBuilder: (_) => [
        CheckedPopupMenuItem(value: false, checked: !dark, child: const Text('Clair')),
        CheckedPopupMenuItem(value: true, checked: dark, child: const Text('Sombre')),
      ],
      child: _Row(
        Icons.palette_outlined,
        'Thème',
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(dark ? Icons.dark_mode_outlined : Icons.wb_sunny_outlined, color: AppColors.accent),
            const SizedBox(width: 8),
            Text(dark ? 'Sombre' : 'Clair', style: TextStyle(fontSize: 13.5, color: AppColors.night)),
            Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.night),
          ],
        ),
      ),
    ),
  );
}

class _FrenchFlag extends StatelessWidget {
  const _FrenchFlag();

  @override
  Widget build(BuildContext context) => const Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      ColoredBox(color: Color(0xFF1F2F8F), child: SizedBox(width: 7, height: 15)),
      ColoredBox(color: Colors.white, child: SizedBox(width: 7, height: 15)),
      ColoredBox(color: Color(0xFFE1283B), child: SizedBox(width: 7, height: 15)),
    ],
  );
}

/// Fond crème avec les vagues orange en haut et en bas.
class _Background extends CustomPainter {
  const _Background();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.background);
    final light = Paint()..color = AppColors.waveLight;
    final strong = Paint()..shader = AppGradients.hero.createShader(Offset.zero & size);

    // haut droite
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.52, 0)
        ..cubicTo(w * 0.6, 50, w * 0.72, 20, w * 0.76, 90)
        ..cubicTo(w * 0.82, 130, w * 0.9, 60, w, 80)
        ..lineTo(w, 0)
        ..close(),
      strong,
    );
    // haut gauche
    canvas.drawPath(
      Path()
        ..moveTo(0, 70)
        ..cubicTo(w * 0.05, 130, w * 0.17, 140, w * 0.12, 200)
        ..cubicTo(w * 0.09, 240, w * 0.01, 220, 0, 250)
        ..close(),
      light,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 110)
        ..cubicTo(w * 0.02, 160, w * 0.09, 160, w * 0.06, 200)
        ..cubicTo(w * 0.04, 225, w * 0.01, 215, 0, 230)
        ..close(),
      strong,
    );
    // bas
    canvas.drawPath(
      Path()
        ..moveTo(0, h - 55)
        ..cubicTo(w * 0.09, h - 50, w * 0.06, h - 8, w * 0.24, h)
        ..lineTo(0, h)
        ..close(),
      strong,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w, h - 70)
        ..cubicTo(w * 0.9, h - 45, w * 0.96, h - 10, w * 0.76, h)
        ..lineTo(w, h)
        ..close(),
      strong,
    );
  }

  @override
  bool shouldRepaint(_Background old) => true;
}
