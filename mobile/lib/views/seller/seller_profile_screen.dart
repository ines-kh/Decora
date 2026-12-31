import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routing/transitions.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_drawer.dart';
import '../../core/widgets/common_widgets.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../../viewmodels/seller_viewmodel.dart';
import '../profile/profile_actions.dart';
import '../profile/profile_header.dart';
import '../profile/settings_screen.dart';

/// Profil du vendeur : nom, photo (Cloudinary), paramètres et déconnexion.
class SellerProfileScreen extends StatelessWidget {
  const SellerProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final ok = await confirmDialog(
      context,
      title: 'Se déconnecter ?',
      message: 'Tu devras te reconnecter pour gérer ton stock.',
      confirmLabel: 'Déconnexion',
    );
    if (ok && context.mounted) await context.read<ProfileViewModel>().signOut();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProfileViewModel>();
    final seller = context.watch<SellerViewModel>();
    final user = vm.user;
    if (user == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          ProfileHeader(
            name: user.displayName.isEmpty ? 'Sans nom' : user.displayName,
            email: user.email,
            photoUrl: user.photoUrl,
            initials: user.initials,
            google: user.isGoogleAccount,
            uploading: vm.uploadingPhoto,
            onMenu: HomeShellScope.maybeOf(context)?.openMenu,
            onSettings: () => Navigator.push(context, fadeThroughRoute(SettingsScreen(profile: vm))),
            onPhoto: () => changeProfilePhoto(context, vm),
            onName: () => editProfileName(context, vm),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: ProfileStat(
                        icon: Icons.celebration_outlined,
                        value: '${seller.rentals.length}',
                        label: 'Décors',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ProfileStat(icon: Icons.outbox_outlined, value: '${seller.itemsOut}', label: 'Sortis'),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ProfileStat(
                        icon: Icons.event_available_outlined,
                        value: '${seller.activeReservations.length}',
                        label: 'En cours',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18)),
                  child: Row(
                    children: [
                      const Icon(Icons.storefront_outlined, color: AppColors.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Compte vendeur : tu gères le stock des décors à louer et le catalogue des meubles à vendre.',
                          style: TextStyle(color: AppColors.night),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                SettingsSections(profile: vm),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: () => _logout(context),
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Se déconnecter'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.peach,
                    foregroundColor: AppColors.primaryDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
