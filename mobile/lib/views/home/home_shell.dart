import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/di/locator.dart';
import '../../repositories/interfaces/auth_repository.dart';
import '../../repositories/interfaces/profile_repository.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../common/coming_soon_screen.dart';
import '../profile/profile_screen.dart';

/// Écran principal avec la barre de navigation (5 onglets).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _pages = <Widget>[
    ComingSoonScreen(
      title: 'Mes pièces',
      icon: Icons.meeting_room_rounded,
      message: 'La gestion de tes pièces arrive bientôt.',
    ),
    ComingSoonScreen(
      title: 'Catalogue 3D',
      icon: Icons.view_in_ar_rounded,
      message: 'Le catalogue de meubles en 3D arrive bientôt.',
    ),
    ComingSoonScreen(
      title: 'Assistant Decora',
      icon: Icons.auto_awesome_rounded,
      message: "L'assistant déco (texte, voix, photo) arrive bientôt.",
    ),
    ComingSoonScreen(title: 'Room Puzzle', icon: Icons.extension_rounded, message: 'Le mini-jeu arrive bientôt.'),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ProfileViewModel(locator<ProfileRepository>(), locator<AuthRepository>()),
      child: Scaffold(
        body: PageTransitionSwitcher(
          duration: const Duration(milliseconds: 400),
          transitionBuilder: (child, primary, secondary) =>
              FadeThroughTransition(animation: primary, secondaryAnimation: secondary, child: child),
          child: KeyedSubtree(key: ValueKey(_index), child: _pages[_index]),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.meeting_room_outlined),
              selectedIcon: Icon(Icons.meeting_room),
              label: 'Pièces',
            ),
            NavigationDestination(
              icon: Icon(Icons.view_in_ar_outlined),
              selectedIcon: Icon(Icons.view_in_ar),
              label: 'Catalogue',
            ),
            NavigationDestination(
              icon: Icon(Icons.auto_awesome_outlined),
              selectedIcon: Icon(Icons.auto_awesome),
              label: 'Assistant',
            ),
            NavigationDestination(
              icon: Icon(Icons.extension_outlined),
              selectedIcon: Icon(Icons.extension),
              label: 'Jeu',
            ),
            NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profil'),
          ],
        ),
      ),
    );
  }
}
