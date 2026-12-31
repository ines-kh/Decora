import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/di/locator.dart';
import '../../core/widgets/app_drawer.dart';
import '../../core/widgets/common_widgets.dart';
import '../../repositories/interfaces/auth_repository.dart';
import '../../repositories/interfaces/catalog_admin_repository.dart';
import '../../repositories/interfaces/catalog_repository.dart';
import '../../repositories/interfaces/item_repository.dart';
import '../../repositories/interfaces/profile_repository.dart';
import '../../repositories/interfaces/rental_repository.dart';
import '../../services/cloudinary_service.dart';
import '../../viewmodels/catalog_viewmodel.dart';
import '../../core/theme/app_theme.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../../viewmodels/seller_viewmodel.dart';
import 'seller_catalog_screen.dart';
import 'seller_profile_screen.dart';
import 'seller_reservations_screen.dart';
import 'seller_stock_screen.dart';

/// Navigation du vendeur : stock des décors, réservations reçues, catalogue des meubles, profil.
class SellerShell extends StatefulWidget {
  const SellerShell({super.key});

  @override
  State<SellerShell> createState() => _SellerShellState();
}

class _SellerShellState extends State<SellerShell> {
  int _index = 0;
  final _visited = <int>{0};
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  void _select(int i) => setState(() {
    _index = i;
    _visited.add(i);
  });

  static const _pages = <Widget>[
    SellerStockScreen(),
    SellerReservationsScreen(),
    SellerCatalogScreen(),
    SellerProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) =>
              SellerViewModel(locator<RentalRepository>(), locator<AuthRepository>(), locator<CloudinaryService>()),
        ),
        ChangeNotifierProvider(
          create: (_) => SellerCatalogViewModel(locator<CatalogAdminRepository>(), locator<CloudinaryService>()),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              CatalogViewModel(locator<CatalogRepository>(), locator<ItemRepository>(), locator<AuthRepository>()),
        ),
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
          drawer: _SellerDrawer(currentIndex: _index, onSelect: _select),
          body: IndexedStack(
            index: _index,
            children: [
              for (var i = 0; i < _pages.length; i++) _visited.contains(i) ? _pages[i] : const SizedBox.shrink(),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: _select,
            destinations: [
              for (final page in kSellerNavPages)
                NavigationDestination(icon: Icon(page.icon), selectedIcon: Icon(page.selectedIcon), label: page.label),
            ],
          ),
        ),
      ),
    );
  }
}

/// Menu latéral du vendeur : navigation, résumé de son activité et déconnexion.
class _SellerDrawer extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onSelect;
  const _SellerDrawer({required this.currentIndex, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileViewModel>();
    final seller = context.watch<SellerViewModel>();
    final user = profile.user;
    final active = seller.reservations.where((r) => r.status.name == 'active').length;
    return AppDrawer(
      name: user?.displayName ?? '',
      email: user?.email ?? '',
      photoUrl: user?.photoUrl,
      verified: (user?.emailVerified ?? false) || (user?.isGoogleAccount ?? false),
      currentIndex: currentIndex,
      pages: kSellerNavPages,
      pills: [
        const DrawerPill(icon: Icons.storefront_rounded, text: 'Vendeur', color: Color(0xFF5BE3A8)),
        DrawerPill(icon: Icons.celebration_rounded, text: '${seller.rentals.length} décors', color: AppColors.accent),
        DrawerPill(icon: Icons.event_available_rounded, text: '$active en cours', color: const Color(0xFFFFB199)),
      ],
      onSelect: (i) {
        Navigator.pop(context);
        onSelect(i);
      },
      onLogout: () async {
        final ok = await confirmDialog(
          context,
          title: 'Se déconnecter ?',
          message: 'Tu devras te reconnecter pour gérer ton stock.',
          confirmLabel: 'Déconnexion',
        );
        if (!ok || !context.mounted) return;
        Navigator.pop(context);
        await profile.signOut();
      },
    );
  }
}
