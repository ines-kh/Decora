import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';

import '../theme/app_theme.dart';
import 'common_widgets.dart';

/// Une page accessible depuis la barre du bas et depuis le menu latéral.
class NavPage {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final String subtitle;
  const NavPage(this.icon, this.selectedIcon, this.label, this.subtitle);
}

/// Pages du menu du vendeur (même ordre que la barre du bas de l'espace vendeur).
const kSellerNavPages = <NavPage>[
  NavPage(Icons.inventory_2_outlined, Icons.inventory_2, 'Stock', 'Tes décors à louer'),
  NavPage(Icons.event_note_outlined, Icons.event_note, 'Réservations', 'Demandes de tes clients'),
  NavPage(Icons.chair_outlined, Icons.chair, 'Catalogue', 'Meubles à vendre'),
  NavPage(Icons.person_outline, Icons.person, 'Profil', 'Ton compte et ta photo'),
];

const kNavPages = <NavPage>[
  NavPage(Icons.meeting_room_outlined, Icons.meeting_room, 'Pièces', 'Tes espaces et ton budget'),
  NavPage(Icons.view_in_ar_outlined, Icons.view_in_ar, 'Catalogue', 'Meubles à explorer en 3D'),
  NavPage(Icons.celebration_outlined, Icons.celebration, 'Fêtes', 'Location de décors'),
  NavPage(Icons.auto_awesome_outlined, Icons.auto_awesome, 'Assistant', 'Conseils déco par IA'),
  NavPage(Icons.extension_outlined, Icons.extension, 'Jeu', 'Room Puzzle et classement'),
  NavPage(Icons.person_outline, Icons.person, 'Profil', 'Ton compte et ta photo'),
];

/// Donne aux écrans un accès au menu latéral du conteneur à onglets.
class HomeShellScope extends InheritedWidget {
  final VoidCallback openMenu;
  final ValueChanged<int> select;
  final int index;

  const HomeShellScope({
    super.key,
    required this.openMenu,
    required this.select,
    required this.index,
    required super.child,
  });

  static HomeShellScope? maybeOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<HomeShellScope>();

  @override
  bool updateShouldNotify(HomeShellScope old) => index != old.index;
}

/// Bouton « menu » à placer en haut à gauche d'un écran : ouvre le menu latéral.
class AppMenuButton extends StatelessWidget {
  final EdgeInsets padding;
  const AppMenuButton({super.key, this.padding = const EdgeInsets.only(left: 12)});

  @override
  Widget build(BuildContext context) {
    final scope = HomeShellScope.maybeOf(context);
    if (scope == null) return const SizedBox.shrink();
    return Center(
      child: Padding(
        padding: padding,
        child: Material(
          color: AppColors.primary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: scope.openMenu,
            child: const Tooltip(
              message: 'Menu',
              child: Padding(
                padding: EdgeInsets.all(9),
                child: Icon(Icons.menu_rounded, color: AppColors.primary, size: 24),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Menu latéral qui s'ouvre à gauche (sidebar de navigation).
class AppDrawer extends StatelessWidget {
  final String name;
  final String email;
  final String? photoUrl;
  final bool verified;
  final int roomCount;
  final double totalBudget;
  final int currentIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onLogout;

  /// Pages du menu (celles du client par défaut ; le vendeur donne les siennes).
  final List<NavPage> pages;

  /// Pastilles du bandeau du haut. Si elles sont données, elles remplacent « pièces » et « budget ».
  final List<DrawerPill>? pills;

  const AppDrawer({
    super.key,
    required this.name,
    required this.email,
    this.photoUrl,
    required this.verified,
    this.roomCount = 0,
    this.totalBudget = 0,
    required this.currentIndex,
    required this.onSelect,
    required this.onLogout,
    this.pages = kNavPages,
    this.pills,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 322,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.horizontal(right: Radius.circular(32))),
      child: Column(
        children: [
          _Header(
            name: name,
            email: email,
            photoUrl: photoUrl,
            verified: verified,
            roomCount: roomCount,
            totalBudget: totalBudget,
            pills: pills,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 8, bottom: 10),
                  child: Text(
                    'NAVIGATION',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4,
                      color: AppColors.muted,
                    ),
                  ),
                ),
                for (var i = 0; i < pages.length; i++)
                  _NavTile(page: pages[i], selected: i == currentIndex, onTap: () => onSelect(i))
                      .animate()
                      .fadeIn(delay: (140 + 80 * i).ms, duration: 300.ms)
                      .slideX(begin: -0.5, delay: (140 + 80 * i).ms, duration: 520.ms, curve: Curves.easeOutBack)
                      .then()
                      .shimmer(duration: i == currentIndex ? 900.ms : 1.ms, color: Colors.white54),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
              child: Animate(
                effects: [
                  FadeEffect(delay: 640.ms, duration: 350.ms),
                  SlideEffect(begin: const Offset(0, 0.6), delay: 640.ms, duration: 450.ms, curve: Curves.easeOutCubic),
                ],
                child: Column(
                  children: [
                    OutlinedButton.icon(
                      onPressed: onLogout,
                      icon: const Icon(Icons.logout_rounded, color: AppColors.error),
                      label: const Text(
                        'Se déconnecter',
                        style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w700),
                      ),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        side: BorderSide(color: AppColors.error.withValues(alpha: 0.5)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text('Decora · version 1.0', style: TextStyle(fontSize: 11.5, color: AppColors.muted)),
                  ],
                ),
              ),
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
  final bool verified;
  final int roomCount;
  final double totalBudget;
  final List<DrawerPill>? pills;

  const _Header({
    required this.name,
    required this.email,
    required this.photoUrl,
    required this.verified,
    required this.roomCount,
    required this.totalBudget,
    this.pills,
  });

  @override
  Widget build(BuildContext context) {
    final money = NumberFormat.decimalPattern('fr_FR');
    final initials = name.trim().isEmpty ? '?' : name.trim().split(' ').take(2).map((p) => p[0].toUpperCase()).join();
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(22, MediaQuery.paddingOf(context).top + 22, 22, 24),
      decoration: const BoxDecoration(
        gradient: AppGradients.deep,
        borderRadius: BorderRadius.only(topRight: Radius.circular(32), bottomLeft: Radius.circular(36)),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -50,
            top: -40,
            child:
                Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.07)),
                ).animate().move(
                  begin: Offset.zero,
                  end: const Offset(24, 16),
                  duration: 3.seconds,
                  curve: Curves.easeInOut,
                ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                        child: Image.asset('assets/images/logo.png', height: 46, semanticLabel: 'Decora'),
                      )
                      .animate()
                      .fadeIn(duration: 350.ms)
                      .slideX(begin: -0.4, duration: 550.ms, curve: Curves.easeOutBack)
                      .then(delay: 400.ms)
                      .shimmer(duration: 1100.ms, color: AppColors.accent.withValues(alpha: 0.6)),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Fermer',
                    onPressed: () => Navigator.maybePop(context),
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                    style: IconButton.styleFrom(backgroundColor: Colors.white.withValues(alpha: 0.14)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
                        child: UserAvatar(photoUrl: photoUrl, initials: initials, radius: 32),
                      )
                      .animate()
                      .scale(begin: const Offset(0.2, 0.2), duration: 650.ms, curve: Curves.elasticOut)
                      .fadeIn(duration: 200.ms),
                  const SizedBox(width: 14),
                  Expanded(
                    child:
                        Text(
                              name.isEmpty ? 'Bienvenue' : name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                            )
                            .animate()
                            .fadeIn(delay: 120.ms, duration: 350.ms)
                            .slideY(begin: 0.6, delay: 120.ms, duration: 450.ms, curve: Curves.easeOutCubic),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                    email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                  )
                  .animate()
                  .fadeIn(delay: 220.ms, duration: 350.ms)
                  .slideY(begin: 0.8, delay: 220.ms, duration: 450.ms, curve: Curves.easeOutCubic),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children:
                    (pills ??
                            [
                              if (verified)
                                const DrawerPill(
                                  icon: Icons.verified_rounded,
                                  text: 'Email vérifié',
                                  color: Color(0xFF5BE3A8),
                                ),
                              DrawerPill(
                                icon: Icons.meeting_room_rounded,
                                text: '$roomCount pièce${roomCount > 1 ? 's' : ''}',
                                color: AppColors.accent,
                              ),
                              DrawerPill(
                                icon: Icons.savings_rounded,
                                text: '${money.format(totalBudget)} DT',
                                color: const Color(0xFFFFB199),
                              ),
                            ])
                        .animate(interval: 90.ms, delay: 320.ms)
                        .fadeIn(duration: 300.ms)
                        .scale(begin: const Offset(0.6, 0.6), curve: Curves.easeOutBack),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Petite pastille d'information du bandeau du menu.
class DrawerPill extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  const DrawerPill({super.key, required this.icon, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  final NavPage page;
  final bool selected;
  final VoidCallback onTap;

  const _NavTile({required this.page, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              gradient: selected ? AppGradients.hero : null,
              color: selected ? null : AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: selected ? AppColors.primary.withValues(alpha: 0.4) : AppColors.brown.withValues(alpha: 0.05),
                  blurRadius: selected ? 14 : 8,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: selected ? Colors.white.withValues(alpha: 0.22) : AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(
                    selected ? page.selectedIcon : page.icon,
                    color: selected ? Colors.white : AppColors.primary,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        page.label,
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: selected ? Colors.white : AppColors.night,
                        ),
                      ),
                      Text(
                        page.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11.5, color: selected ? Colors.white70 : AppColors.muted),
                      ),
                    ],
                  ),
                ),
                Icon(
                  selected ? Icons.circle : Icons.chevron_right_rounded,
                  size: selected ? 9 : 22,
                  color: selected ? Colors.white : AppColors.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
