import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/di/locator.dart';
import '../../repositories/interfaces/auth_repository.dart';
import '../../repositories/interfaces/catalog_admin_repository.dart';
import '../../repositories/interfaces/catalog_repository.dart';
import '../../repositories/interfaces/item_repository.dart';
import '../../repositories/interfaces/profile_repository.dart';
import '../../repositories/interfaces/rental_repository.dart';
import '../../services/cloudinary_service.dart';
import '../../viewmodels/catalog_viewmodel.dart';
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
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: [
            for (var i = 0; i < _pages.length; i++) _visited.contains(i) ? _pages[i] : const SizedBox.shrink(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() {
            _index = i;
            _visited.add(i);
          }),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined),
              selectedIcon: Icon(Icons.inventory_2),
              label: 'Stock',
            ),
            NavigationDestination(
              icon: Icon(Icons.event_note_outlined),
              selectedIcon: Icon(Icons.event_note),
              label: 'Réservations',
            ),
            NavigationDestination(
              icon: Icon(Icons.chair_outlined),
              selectedIcon: Icon(Icons.chair),
              label: 'Catalogue',
            ),
            NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profil'),
          ],
        ),
      ),
    );
  }
}
