import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_drawer.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/photo_picker.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../../viewmodels/rooms_viewmodel.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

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
    final user = vm.user;
    if (user == null) return const Center(child: CircularProgressIndicator());

    return Scaffold(
      appBar: AppBar(title: const Text('Mon profil'), leading: const AppMenuButton(), leadingWidth: 64),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Stack(
              children: [
                Hero(
                  tag: 'avatar',
                  child: UserAvatar(photoUrl: user.photoUrl, initials: user.initials, radius: 56),
                ),
                if (vm.uploadingPhoto)
                  const Positioned.fill(
                    child: CircleAvatar(
                      backgroundColor: Colors.black38,
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                  ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Material(
                    color: AppColors.primary,
                    shape: const CircleBorder(),
                    child: IconButton(
                      tooltip: 'Changer la photo',
                      icon: const Icon(Icons.camera_alt_outlined, color: Colors.white, size: 20),
                      onPressed: vm.uploadingPhoto ? null : () => _changePhoto(context),
                    ),
                  ),
                ),
              ],
            ),
          ).animate().scale(curve: Curves.easeOutBack, duration: 500.ms),
          const SizedBox(height: 16),
          Center(
            child: Text(
              user.displayName.isEmpty ? 'Sans nom' : user.displayName,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          Center(
            child: Text(user.email, style: TextStyle(color: Colors.grey.shade600)),
          ),
          const SizedBox(height: 8),
          Center(
            child: Chip(
              avatar: Icon(
                user.isGoogleAccount ? Icons.g_mobiledata : Icons.verified_outlined,
                color: AppColors.success,
                size: 20,
              ),
              label: Text(user.isGoogleAccount ? 'Compte Google' : 'Email vérifié'),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _StatTile(label: 'Pièces', value: '${rooms.rooms.length}', icon: Icons.meeting_room),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatTile(
                  label: 'Budget total',
                  value: rooms.totalBudget.toStringAsFixed(0),
                  icon: Icons.savings_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: const Text('Modifier le nom'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _editName(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.photo_camera_outlined),
                  title: const Text('Changer la photo de profil'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _changePhoto(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.logout, color: AppColors.error),
                  title: const Text('Se déconnecter', style: TextStyle(color: AppColors.error)),
                  onTap: () => _logout(context),
                ),
              ],
            ),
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
  const _StatTile({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(height: 6),
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
