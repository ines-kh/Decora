import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Une ligne de menu du profil ou des paramètres.
class MenuEntry {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  const MenuEntry(this.icon, this.title, {this.subtitle, this.onTap});
}

/// Carte blanche arrondie qui regroupe des lignes de menu.
class MenuCard extends StatelessWidget {
  final List<MenuEntry> entries;
  const MenuCard({super.key, required this.entries});

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    elevation: 2,
    shadowColor: AppColors.primary.withValues(alpha: 0.25),
    borderRadius: BorderRadius.circular(22),
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        for (final (i, e) in entries.indexed) ...[
          if (i > 0) const Divider(height: 1, indent: 56, color: AppColors.peach),
          ListTile(
            dense: true,
            onTap: e.onTap,
            leading: Icon(e.icon, color: AppColors.primary, size: 22),
            title: Text(e.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5)),
            subtitle: e.subtitle == null ? null : Text(e.subtitle!, style: const TextStyle(fontSize: 12)),
            trailing: e.onTap == null ? null : const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ],
    ),
  );
}
