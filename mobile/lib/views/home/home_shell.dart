import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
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
import '../../repositories/interfaces/room_repository.dart';
import '../../repositories/interfaces/score_repository.dart';
import '../../services/cloudinary_service.dart';
import '../../viewmodels/catalog_viewmodel.dart';
import '../../viewmodels/chat_viewmodel.dart';
import '../../viewmodels/favorites_viewmodel.dart';
import '../../viewmodels/game_viewmodel.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../../viewmodels/rooms_viewmodel.dart';
import '../assistant/assistant_screen.dart';
import '../catalog/catalog_screen.dart';
import '../game/game_screen.dart';
import '../profile/profile_screen.dart';
import '../rooms/rooms_screen.dart';

/// Écran principal avec la barre de navigation (5 onglets).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  static const _pages = <Widget>[RoomsScreen(), CatalogScreen(), AssistantScreen(), GameScreen(), ProfileScreen()];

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
        select: (i) => setState(() => _index = i),
        openMenu: () => _scaffoldKey.currentState?.openDrawer(),
        child: Scaffold(
          key: _scaffoldKey,
          drawer: _ShellDrawer(currentIndex: _index, onSelect: (i) => setState(() => _index = i)),
          body: PageTransitionSwitcher(
            duration: const Duration(milliseconds: 400),
            transitionBuilder: (child, primary, secondary) =>
                FadeThroughTransition(animation: primary, secondaryAnimation: secondary, child: child),
            child: KeyedSubtree(key: ValueKey(_index), child: _pages[_index]),
          ),
          bottomNavigationBar: _RoundedBar(
            child: NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: [
                for (final page in kNavPages)
                  NavigationDestination(
                    icon: Icon(page.icon),
                    selectedIcon: Icon(page.selectedIcon),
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
