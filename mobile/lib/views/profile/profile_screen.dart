import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_drawer.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/photo_picker.dart';
import '../../core/widgets/room_cover.dart';
import '../../game/rewards.dart';
import '../../viewmodels/game_viewmodel.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../../viewmodels/rooms_viewmodel.dart';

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

  Future<void> _changePhoto(BuildContext context) async {
    final file = await pickImage(context);
    if (file == null || !context.mounted) return;
    final vm = context.read<ProfileViewModel>();
    final ok = await vm.updatePhoto(file);
    if (context.mounted) showAppSnack(context, ok ? 'Photo mise à jour.' : vm.errorMessage!, error: !ok);
  }

  Future<void> _editName(BuildContext context) async {
    final vm = context.read<ProfileViewModel>();
    final controller = TextEditingController(text: vm.user?.displayName);
    final formKey = GlobalKey<FormState>();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Modifier le nom'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            validator: Validators.name,
            decoration: const InputDecoration(labelText: 'Nom complet'),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) Navigator.pop(ctx, controller.text.trim());
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    if (name == null || !context.mounted) return;
    final ok = await vm.updateName(name);
    if (context.mounted) showAppSnack(context, ok ? 'Nom mis à jour.' : vm.errorMessage!, error: !ok);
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

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProfileViewModel>();
    final rooms = context.watch<RoomsViewModel>();
    final game = context.watch<GameViewModel>();
    final user = vm.user;
    if (user == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final scope = HomeShellScope.maybeOf(context);

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _Header(
            name: user.displayName.isEmpty ? 'Sans nom' : user.displayName,
            email: user.email,
            photoUrl: user.photoUrl,
            initials: user.initials,
            google: user.isGoogleAccount,
            uploading: vm.uploadingPhoto,
            onMenu: scope?.openMenu,
            onPhoto: () => _changePhoto(context),
            onName: () => _editName(context),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _StatTile(
                        label: 'Pièces',
                        value: '${rooms.rooms.length}',
                        icon: Icons.meeting_room_rounded,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatTile(
                        label: 'Budget total',
                        value: _money.format(rooms.totalBudget),
                        icon: Icons.savings_rounded,
                        color: AppColors.secondary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatTile(
                        label: 'Étoiles',
                        value: '${game.progress.totalStars}',
                        icon: Icons.star_rounded,
                        color: AppColors.accent,
                      ),
                    ),
                  ],
                ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.1),
                const SizedBox(height: 16),
                _RankCard(
                  game: game,
                  onOpen: scope == null ? null : () => scope.select(3),
                ).animate().fadeIn(delay: 100.ms, duration: 350.ms).slideY(begin: 0.1),
                const SizedBox(height: 16),
                _BudgetSplit(rooms: rooms).animate().fadeIn(delay: 200.ms, duration: 350.ms).slideY(begin: 0.1),
                const SizedBox(height: 16),
                Material(
                  color: Colors.white,
                  elevation: 3,
                  shadowColor: AppColors.night.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(22),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      _ActionTile(
                        icon: Icons.badge_outlined,
                        title: 'Modifier mon nom',
                        onTap: () => _editName(context),
                      ),
                      const Divider(height: 1, indent: 62),
                      _ActionTile(
                        icon: Icons.photo_camera_outlined,
                        title: 'Changer ma photo de profil',
                        onTap: () => _changePhoto(context),
                      ),
                      const Divider(height: 1, indent: 62),
                      _ActionTile(
                        icon: user.isGoogleAccount ? Icons.g_mobiledata_rounded : Icons.verified_user_outlined,
                        title: user.isGoogleAccount ? 'Connecté avec Google' : 'Email vérifié',
                        subtitle: user.email,
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 300.ms, duration: 350.ms).slideY(begin: 0.1),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () => _logout(context),
                  icon: const Icon(Icons.logout_rounded, color: AppColors.error),
                  label: const Text(
                    'Se déconnecter',
                    style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w700),
                  ),
                  style: OutlinedButton.styleFrom(side: BorderSide(color: AppColors.error.withValues(alpha: 0.5))),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String name;
  final String email;
  final String? photoUrl;
  final String initials;
  final bool google;
  final bool uploading;
  final VoidCallback? onMenu;
  final VoidCallback onPhoto;
  final VoidCallback onName;

  const _Header({
    required this.name,
    required this.email,
    required this.photoUrl,
    required this.initials,
    required this.google,
    required this.uploading,
    required this.onMenu,
    required this.onPhoto,
    required this.onName,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 12, 20, 26),
      decoration: const BoxDecoration(
        gradient: AppGradients.deep,
        borderRadius: BorderRadius.only(bottomLeft: Radius.circular(36), bottomRight: Radius.circular(36)),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: -40,
            top: -30,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.07)),
            ),
          ),
          Column(
            children: [
              Row(
                children: [
                  if (onMenu != null)
                    IconButton(
                      tooltip: 'Menu',
                      onPressed: onMenu,
                      icon: const Icon(Icons.menu_rounded, color: Colors.white),
                      style: IconButton.styleFrom(backgroundColor: Colors.white.withValues(alpha: 0.16)),
                    ),
                  const Spacer(),
                  const Text(
                    'Mon profil',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 17),
                  ),
                  const Spacer(),
                  const SizedBox(width: 48),
                ],
              ),
              const SizedBox(height: 14),
              Stack(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
                    child: UserAvatar(photoUrl: photoUrl, initials: initials, radius: 52),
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
              const SizedBox(height: 14),
              InkWell(
                onTap: onName,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.edit_rounded, color: Colors.white70, size: 16),
                    ],
                  ),
                ),
              ),
              Text(email, style: const TextStyle(color: Colors.white70, fontSize: 13)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      google ? Icons.g_mobiledata_rounded : Icons.verified_rounded,
                      color: const Color(0xFF5BE3A8),
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      google ? 'Compte Google' : 'Email vérifié',
                      style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600),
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

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _StatTile({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.2), blurRadius: 12, offset: const Offset(0, 5))],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.14), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 8),
          FittedBox(
            child: Text(value, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800)),
          ),
          Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 11.5)),
        ],
      ),
    );
  }
}

/// Rang du joueur et accès à la collection de trophées.
class _RankCard extends StatelessWidget {
  final GameViewModel game;
  final VoidCallback? onOpen;
  const _RankCard({required this.game, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final next = game.nextRank;
    return Container(
      decoration: BoxDecoration(
        gradient: AppGradients.hero,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(color: AppColors.primary.withValues(alpha: 0.35), blurRadius: 16, offset: const Offset(0, 8)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onOpen,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), shape: BoxShape.circle),
                  child: Text(game.rank.emoji, style: const TextStyle(fontSize: 28)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        game.rank.title,
                        style: const TextStyle(color: Colors.white, fontSize: 17.5, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${game.trophiesUnlocked} / ${RewardsEngine.trophies.length} trophées 3D · ${game.progress.totalScore} points',
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: game.rankProgress,
                          minHeight: 7,
                          color: Colors.white,
                          backgroundColor: Colors.white.withValues(alpha: 0.28),
                        ),
                      ),
                      if (next != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Prochain rang : ${next.title}',
                          style: const TextStyle(color: Colors.white70, fontSize: 11),
                        ),
                      ],
                    ],
                  ),
                ),
                if (onOpen != null) const Icon(Icons.chevron_right_rounded, color: Colors.white),
              ],
            ),
          ),
        ),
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(color: AppColors.night.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 5)),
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
            Text(
              'Crée une pièce pour voir ta répartition.',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            )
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
                        backgroundColor: Colors.black.withValues(alpha: 0.06),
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

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  const _ActionTile({required this.icon, required this.title, this.subtitle, this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppColors.primary, size: 21),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5)),
      subtitle: subtitle == null ? null : Text(subtitle!, style: const TextStyle(fontSize: 12)),
      trailing: onTap == null ? null : const Icon(Icons.chevron_right_rounded),
    );
  }
}
