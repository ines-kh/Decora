import 'package:flutter/material.dart';

import '../../core/widgets/common_widgets.dart';
import '../../viewmodels/profile_viewmodel.dart';
import 'menu_card.dart';
import 'profile_actions.dart';

/// Paramètres : compte, favoris et informations sur l'application.
class SettingsScreen extends StatelessWidget {
  final ProfileViewModel profile;
  final VoidCallback onFavorites;
  const SettingsScreen({super.key, required this.profile, required this.onFavorites});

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

  @override
  Widget build(BuildContext context) {
    Widget title(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(6, 14, 0, 8),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          title('Compte'),
          MenuCard(
            entries: [
              MenuEntry(Icons.person_outline, 'Modifier mon nom', onTap: () => editProfileName(context, profile)),
              MenuEntry(
                Icons.photo_camera_outlined,
                'Changer ma photo',
                onTap: () => changeProfilePhoto(context, profile),
              ),
              if (profile.user?.isGoogleAccount ?? false)
                const MenuEntry(Icons.g_mobiledata_rounded, 'Connecté avec Google')
              else
                MenuEntry(Icons.lock_outline, 'Changer mon mot de passe', onTap: () => _resetPassword(context)),
            ],
          ),
          title('Mes contenus'),
          MenuCard(entries: [MenuEntry(Icons.favorite_border, 'Mes favoris', onTap: onFavorites)]),
          title('À propos'),
          const MenuCard(entries: [MenuEntry(Icons.info_outline, 'Version de l\'application', subtitle: '1.0')]),
        ],
      ),
    );
  }
}
