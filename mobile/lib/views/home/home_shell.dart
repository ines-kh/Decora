import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/di/locator.dart';
import '../../repositories/interfaces/ai_repository.dart';
import '../../repositories/interfaces/auth_repository.dart';
import '../../repositories/interfaces/catalog_repository.dart';
import '../../repositories/interfaces/item_repository.dart';
import '../../repositories/interfaces/profile_repository.dart';
import '../../repositories/interfaces/room_repository.dart';
import '../../repositories/interfaces/score_repository.dart';
import '../../services/cloudinary_service.dart';
import '../../viewmodels/catalog_viewmodel.dart';
import '../../viewmodels/chat_viewmodel.dart';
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

  static const _pages = <Widget>[
    RoomsScreen(),
    CatalogScreen(),
    AssistantScreen(),
    GameScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => RoomsViewModel(
            locator<RoomRepository>(),
            locator<AuthRepository>(),
            locator<CloudinaryService>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => CatalogViewModel(
            locator<CatalogRepository>(),
            locator<ItemRepository>(),
            locator<AuthRepository>(),
          ),
        ),
        ChangeNotifierProvider(create: (_) => GameViewModel(locator<ScoreRepository>())),
        ChangeNotifierProvider(create: (_) => ChatViewModel(locator<AiRepository>())),
        ChangeNotifierProvider(
          create: (_) => ProfileViewModel(locator<ProfileRepository>(), locator<AuthRepository>()),
        ),
      ],
      child: Scaffold(
        body: PageTransitionSwitcher(
          duration: const Duration(milliseconds: 400),
          transitionBuilder: (child, primary, secondary) => FadeThroughTransition(
            animation: primary,
            secondaryAnimation: secondary,
            child: child,
          ),
          child: KeyedSubtree(key: ValueKey(_index), child: _pages[_index]),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.meeting_room_outlined), selectedIcon: Icon(Icons.meeting_room), label: 'Pièces'),
            NavigationDestination(
                icon: Icon(Icons.view_in_ar_outlined), selectedIcon: Icon(Icons.view_in_ar), label: 'Catalogue'),
            NavigationDestination(
                icon: Icon(Icons.auto_awesome_outlined), selectedIcon: Icon(Icons.auto_awesome), label: 'Assistant'),
            NavigationDestination(
                icon: Icon(Icons.extension_outlined), selectedIcon: Icon(Icons.extension), label: 'Jeu'),
            NavigationDestination(
                icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profil'),
          ],
        ),
      ),
    );
  }
}
