import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/routing/transitions.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_drawer.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/room_cover.dart';
import '../../game/rewards.dart';
import '../../viewmodels/catalog_viewmodel.dart';
import '../../viewmodels/favorites_viewmodel.dart';
import '../../viewmodels/game_viewmodel.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../../viewmodels/rental_viewmodel.dart';
import '../../viewmodels/rooms_viewmodel.dart';
import '../rentals/my_reservations_screen.dart';
import 'favorites_screen.dart';
import 'help_screen.dart';
import 'menu_card.dart';
import 'profile_actions.dart';
import 'profile_header.dart';
import 'settings_screen.dart';

final _money = NumberFormat.currency(locale: 'fr_FR', symbol: 'DT', decimalDigits: 0);

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    // Le rang et les trophées viennent du serveur : on les charge si l'onglet Jeu n'a pas encore été ouvert.
    final game = context.read<GameViewModel>();
    if (!game.loaded) WidgetsBinding.instance.addPostFrameCallback((_) => game.load());
  }

  Future<void> _logout(BuildContext context) async {
    final ok = await confirmDialog(
      context,
      title: 'Se déconnecter ?',
      message: 'Tu devras te reconnecter pour accéder à tes pièces.',
      confirmLabel: 'Déconnexion',
    );
    if (ok && context.mounted) await context.read<ProfileViewModel>().signOut();
  }

  /// Ouvre « Mes favoris » en lui transmettant les données des onglets.
  void _openFavorites() {
    final scope = HomeShellScope.maybeOf(context);
    final favorites = context.read<FavoritesViewModel?>();
    final catalog = context.read<CatalogViewModel>();
    final rooms = context.read<RoomsViewModel>();
    final navigator = Navigator.of(context);
    navigator.push(
      fadeThroughRoute(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<FavoritesViewModel?>.value(value: favorites),
            ChangeNotifierProvider.value(value: catalog),
            ChangeNotifierProvider.value(value: rooms),
          ],
          child: FavoritesScreen(
            onDiscover: scope == null
                ? null
                : () {
                    navigator.popUntil((r) => r.isFirst);
                    scope.select(1);
                  },
          ),
        ),
      ),
    );
  }

  /// Ouvre « Mes réservations » (décors de fête loués) avec les données de l'onglet Fêtes.
  void _openReservations() {
    final rentals = context.read<RentalViewModel>();
    Navigator.push(
      context,
      fadeThroughRoute(ChangeNotifierProvider.value(value: rentals, child: const MyReservationsScreen())),
    );
  }

  void _openSettings() => Navigator.push(
    context,
    fadeThroughRoute(SettingsScreen(profile: context.read<ProfileViewModel>(), onFavorites: _openFavorites)),
  );

  void _openHelp() {
    final scope = HomeShellScope.maybeOf(context);
    final navigator = Navigator.of(context);
    navigator.push(
      fadeThroughRoute(
        HelpScreen(
          onChat: scope == null
              ? null
              : () {
                  navigator.popUntil((r) => r.isFirst);
                  scope.select(3);
                },
        ),
      ),
    );
  }

  void _showBudget(RoomsViewModel rooms) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: _BudgetSplit(rooms: rooms),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProfileViewModel>();
    final rooms = context.watch<RoomsViewModel>();
    final game = context.watch<GameViewModel>();
    final favorites = context.watch<FavoritesViewModel?>();
    final user = vm.user;
    if (user == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final scope = HomeShellScope.maybeOf(context);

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
            onMenu: scope?.openMenu,
            onSettings: _openSettings,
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
                        icon: Icons.view_in_ar_rounded,
                        value: '${rooms.rooms.length}',
                        label: 'Pièces',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ProfileStat(
                        icon: Icons.favorite_border_rounded,
                        value: '${favorites?.count ?? 0}',
                        label: 'Favoris',
                        onTap: _openFavorites,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ProfileStat(
                        icon: Icons.star_rounded,
                        value: '${game.progress.totalStars}',
                        label: 'Étoiles',
                      ),
                    ),
                  ],
                ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.1),
                const SizedBox(height: 14),
                BudgetCard(total: _money.format(rooms.totalBudget), onTap: () => _showBudget(rooms)),
                const SizedBox(height: 14),
                MenuCard(
                  entries: [
                    MenuEntry(Icons.meeting_room_outlined, 'Mes pièces', onTap: () => scope?.select(0)),
                    MenuEntry(Icons.favorite_border, 'Mes favoris', onTap: _openFavorites),
                    MenuEntry(Icons.event_available_outlined, 'Mes réservations', onTap: _openReservations),
                    MenuEntry(
                      Icons.emoji_events_outlined,
                      'Mes trophées',
                      subtitle: '${game.rank.title} · ${game.trophiesUnlocked} / ${RewardsEngine.trophies.length}',
                      onTap: () => scope?.select(4),
                    ),
                    MenuEntry(Icons.settings_outlined, 'Paramètres', onTap: _openSettings),
                    MenuEntry(Icons.help_outline, 'Aide & Support', onTap: _openHelp),
                    MenuEntry(
                      Icons.info_outline,
                      'À propos',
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

/// Part de chaque pièce dans le budget total.
class _BudgetSplit extends StatelessWidget {
  final RoomsViewModel rooms;
  const _BudgetSplit({required this.rooms});

  @override
  Widget build(BuildContext context) {
    final list = [...rooms.rooms]..sort((a, b) => b.budget.compareTo(a.budget));
    final total = rooms.totalBudget;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(color: AppColors.brown.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 5)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.pie_chart_rounded, color: AppColors.primary, size: 20),
              SizedBox(width: 8),
              Text('Répartition du budget', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
            ],
          ),
          const SizedBox(height: 12),
          if (list.isEmpty)
            Text('Crée une pièce pour voir ta répartition.', style: TextStyle(color: AppColors.muted, fontSize: 13))
          else
            for (final room in list.take(6))
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(room.type.emoji),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            room.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
                          ),
                        ),
                        Text(
                          _money.format(room.budget),
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: total <= 0 ? 0 : (room.budget / total).clamp(0, 1).toDouble(),
                        minHeight: 8,
                        color: room.type.colors.first,
                        backgroundColor: AppColors.hairline,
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
