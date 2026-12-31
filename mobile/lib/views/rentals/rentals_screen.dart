import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/routing/transitions.dart';
import '../../core/widgets/app_drawer.dart';
import '../../core/widgets/common_widgets.dart';
import '../../viewmodels/rental_viewmodel.dart';
import 'my_reservations_screen.dart';
import 'rental_detail_screen.dart';
import 'rental_3d_screen.dart';
import 'rental_widgets.dart';

/// Onglet « Fêtes » : décors à louer pour un mariage, des fiançailles ou un anniversaire.
class RentalsScreen extends StatefulWidget {
  const RentalsScreen({super.key});

  @override
  State<RentalsScreen> createState() => _RentalsScreenState();
}

class _RentalsScreenState extends State<RentalsScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _openReservations(RentalViewModel vm) {
    Navigator.of(context)
        .push(fadeThroughRoute(ChangeNotifierProvider.value(value: vm, child: const MyReservationsScreen())));
  }

  void _openDetail(RentalViewModel vm, String id) {
    Navigator.of(context).push(
      fadeThroughRoute(
        ChangeNotifierProvider.value(
          value: vm,
          child: RentalDetailScreen(rentalId: id),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RentalViewModel>();
    final active = vm.activeReservations.length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Location de fêtes'),
        leading: const AppMenuButton(),
        leadingWidth: 64,
        actions: [
          IconButton(
            tooltip: 'Mes réservations',
            onPressed: () => _openReservations(vm),
            icon: Badge(
              isLabelVisible: active > 0,
              label: Text('$active'),
              child: const Icon(Icons.event_available_outlined),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _search,
              onChanged: (v) {
                vm.search(v);
                setState(() {});
              },
              decoration: InputDecoration(
                hintText: 'Rechercher un décor…',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _search.clear();
                          vm.search('');
                          setState(() {});
                        },
                      ),
              ),
            ),
          ),
          PartyChips(selected: vm.party, onSelected: vm.selectParty),
          const SizedBox(height: 8),
          Expanded(child: _content(vm)),
        ],
      ),
    );
  }

  Widget _content(RentalViewModel vm) {
    if (!vm.loaded) {
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 4,
        itemBuilder: (_, _) =>
            const Padding(padding: EdgeInsets.only(bottom: 12), child: ShimmerBox(height: 112, radius: 18)),
      );
    }
    if (vm.loadError != null) {
      return EmptyState(icon: Icons.cloud_off_outlined, title: 'Décors indisponibles', message: vm.loadError!);
    }
    final items = vm.items;
    if (items.isEmpty) {
      return const EmptyState(
        icon: Icons.celebration_outlined,
        title: 'Aucun décor',
        message: 'Aucun décor ne correspond. Les vendeurs ajoutent leurs décors ici : repasse bientôt !',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: items.length,
      itemBuilder: (context, i) => RentalCard(
        rental: items[i],
        onTap: () => _openDetail(vm, items[i].id),
        onView3D: () =>
            Navigator.push(context, MaterialPageRoute<void>(builder: (_) => Rental3DScreen(rental: items[i]))),
      ).animate().fadeIn(delay: (50 * (i % 6)).ms).slideY(begin: 0.08),
    );
  }
}
