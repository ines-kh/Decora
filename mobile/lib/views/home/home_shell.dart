import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/di/locator.dart';
import '../../core/widgets/app_drawer.dart';
import '../../core/widgets/common_widgets.dart';
import '../../repositories/interfaces/ai_repository.dart';
import '../../repositories/interfaces/auth_repository.dart';
import '../../repositories/interfaces/catalog_repository.dart';
import '../../repositories/interfaces/favorites_repository.dart';
import '../../repositories/interfaces/item_repository.dart';
import '../../repositories/interfaces/profile_repository.dart';
import '../../repositories/interfaces/rental_repository.dart';
import '../../repositories/interfaces/room_repository.dart';
import '../../repositories/interfaces/score_repository.dart';
import '../../services/cloudinary_service.dart';
import '../../viewmodels/catalog_viewmodel.dart';
import '../../viewmodels/chat_viewmodel.dart';
import '../../viewmodels/favorites_viewmodel.dart';
import '../../viewmodels/game_viewmodel.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../../viewmodels/rental_viewmodel.dart';
import '../../viewmodels/rooms_viewmodel.dart';
import '../assistant/assistant_screen.dart';
import '../catalog/catalog_screen.dart';
import '../game/game_screen.dart';
import '../profile/profile_screen.dart';
import '../rentals/rentals_screen.dart';
import '../rooms/rooms_screen.dart';

/// Écran principal du client avec la barre de navigation (6 onglets).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  int _previous = 0;
  // Les onglets déjà ouverts restent en mémoire (IndexedStack) ; les autres ne sont construits qu'à la première visite.
  final _visited = <int>{0};
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  void _select(int i) => setState(() {
    _previous = _index;
    _index = i;
    _visited.add(i);
  });

  static const _pages = <Widget>[
    RoomsScreen(),
    CatalogScreen(),
    RentalsScreen(),
    AssistantScreen(),
    GameScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) =>
              RoomsViewModel(locator<RoomRepository>(), locator<AuthRepository>(), locator<CloudinaryService>()),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              CatalogViewModel(locator<CatalogRepository>(), locator<ItemRepository>(), locator<AuthRepository>()),
        ),
        ChangeNotifierProvider(create: (_) => RentalViewModel(locator<RentalRepository>(), locator<AuthRepository>())),
        ChangeNotifierProvider(create: (_) => GameViewModel(locator<ScoreRepository>(), locator<CatalogRepository>())),
        ChangeNotifierProvider<FavoritesViewModel?>(
          create: (_) => FavoritesViewModel(locator<FavoritesRepository>(), locator<AuthRepository>()),
        ),
        ChangeNotifierProvider(create: (_) => ChatViewModel(locator<AiRepository>())),
        ChangeNotifierProvider(
          create: (_) => ProfileViewModel(locator<ProfileRepository>(), locator<AuthRepository>()),
        ),
      ],
      child: HomeShellScope(
        index: _index,
        select: _select,
        openMenu: () => _scaffoldKey.currentState?.openDrawer(),
        child: Scaffold(
          key: _scaffoldKey,
          drawer: _ShellDrawer(currentIndex: _index, onSelect: _select),
          body: IndexedStack(
            index: _index,
            children: [
              for (var i = 0; i < _pages.length; i++)
                _visited.contains(i)
                    ? _TabEntrance(active: i == _index, fromRight: _index >= _previous, child: _pages[i])
                    : const SizedBox.shrink(),
            ],
          ),
          bottomNavigationBar: _RoundedBar(
            child: NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: _select,
              destinations: [
                for (final page in kNavPages)
                  NavigationDestination(
                    icon: Icon(page.icon),
                    selectedIcon: Icon(page.selectedIcon)
                        .animate()
                        .scale(begin: const Offset(0.5, 0.5), duration: 450.ms, curve: Curves.elasticOut),
                    label: page.label,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Coins supérieurs arrondis et ombre douce autour de la barre de navigation.
class _RoundedBar extends StatelessWidget {
  final Widget child;
  const _RoundedBar({required this.child});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      boxShadow: [
        BoxShadow(color: AppColors.primary.withValues(alpha: 0.18), blurRadius: 22, offset: const Offset(0, -4)),
      ],
    ),
    child: ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: child,
    ),
  );
}

/// Contenu du menu latéral : lit le profil et les pièces fournis plus haut.
class _ShellDrawer extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onSelect;

  const _ShellDrawer({required this.currentIndex, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileViewModel>();
    final rooms = context.watch<RoomsViewModel>();
    final user = profile.user;
    return AppDrawer(
      name: user?.displayName ?? '',
      email: user?.email ?? '',
      photoUrl: user?.photoUrl,
      verified: (user?.emailVerified ?? false) || (user?.isGoogleAccount ?? false),
      roomCount: rooms.rooms.length,
      totalBudget: rooms.totalBudget,
      currentIndex: currentIndex,
      onSelect: (i) {
        Navigator.pop(context);
        onSelect(i);
      },
      onLogout: () async {
        // La confirmation s'affiche par-dessus le menu, qui se ferme seulement après le « oui ».
        final ok = await confirmDialog(
          context,
          title: 'Se déconnecter ?',
          message: 'Tu devras te reconnecter pour accéder à tes pièces.',
          confirmLabel: 'Déconnexion',
        );
        if (!ok || !context.mounted) return;
        Navigator.pop(context);
        await profile.signOut();
      },
    );
  }
}

/// Fait entrer l'onglet choisi avec un fondu, un léger glissement et un petit zoom.
/// Les onglets restent en mémoire : seule l'animation rejoue à chaque retour sur l'onglet.
class _TabEntrance extends StatefulWidget {
  final bool active;
  final bool fromRight;
  final Widget child;
  const _TabEntrance({required this.active, required this.fromRight, required this.child});

  @override
  State<_TabEntrance> createState() => _TabEntranceState();
}

class _TabEntranceState extends State<_TabEntrance> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
    value: 1,
  );
  late final Animation<double> _curve = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);

  @override
  void initState() {
    super.initState();
    if (widget.active) _c.forward(from: 0);
  }

  @override
  void didUpdateWidget(_TabEntrance old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dx = widget.fromRight ? 0.08 : -0.08;
    return AnimatedBuilder(
      animation: _curve,
      builder: (context, child) => Opacity(
        opacity: _curve.value.clamp(0.0, 1.0),
        child: FractionalTranslation(
          translation: Offset(dx * (1 - _curve.value), 0),
          child: Transform.scale(scale: 0.96 + 0.04 * _curve.value, child: child),
        ),
      ),
      child: widget.child,
    );
  }
}
