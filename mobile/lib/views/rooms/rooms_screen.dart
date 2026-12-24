import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_drawer.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/routing/transitions.dart';
import '../../core/widgets/room_cover.dart';
import '../../models/room.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../../viewmodels/rooms_viewmodel.dart';
import '../home/featured_carousel.dart';
import '../inspiration/home_sections.dart';
import 'room_detail_screen.dart';
import 'room_form_screen.dart';

final _money = NumberFormat.currency(locale: 'fr_FR', symbol: 'DT', decimalDigits: 0);

class RoomsScreen extends StatelessWidget {
  const RoomsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RoomsViewModel>();
    final user = context.watch<ProfileViewModel>().user;
    final firstName = (user?.displayName ?? '').split(' ').first;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  children: [
                    const AppMenuButton(padding: EdgeInsets.only(right: 14)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bonjour ${firstName.isEmpty ? '' : firstName} 👋',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text('Tes espaces à aménager', style: TextStyle(color: AppColors.muted)),
                        ],
                      ),
                    ),
                    UserAvatar(photoUrl: user?.photoUrl, initials: user?.initials ?? '?', radius: 24),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: _HeroBanner(
                onStart: () => Navigator.push(
                  context,
                  fadeThroughRoute(ChangeNotifierProvider.value(value: vm, child: const RoomFormScreen())),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: FeaturedCarousel()),
            const SliverToBoxAdapter(child: HomeInspirations()),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 6, 20, 0),
                child: Text('Mes pièces', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              ),
            ),
            SliverToBoxAdapter(child: _SummaryCard(vm: vm)),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: TextField(
                  onChanged: vm.search,
                  decoration: const InputDecoration(hintText: 'Rechercher une pièce…', prefixIcon: Icon(Icons.search)),
                ),
              ),
            ),
            if (vm.isFirstLoad)
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverGrid.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.82,
                  children: List.generate(4, (_) => const ShimmerBox(radius: 18)),
                ),
              )
            else if (vm.errorMessage != null && vm.rooms.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(icon: Icons.cloud_off_rounded, title: 'Oups', message: vm.errorMessage!),
              )
            else if (vm.rooms.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.add_home_outlined,
                  title: 'Aucune pièce',
                  message: 'Appuie sur « Nouvelle pièce » pour créer ta première pièce.',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.82,
                  ),
                  itemCount: vm.rooms.length,
                  itemBuilder: (context, i) =>
                      _RoomCard(room: vm.rooms[i])
                          .animate()
                          .fadeIn(delay: (60 * i).ms, duration: 350.ms)
                          .slideY(begin: 0.15),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: OpenContainer(
        transitionDuration: const Duration(milliseconds: 500),
        closedShape: const StadiumBorder(),
        closedColor: AppColors.primary,
        openColor: AppColors.background,
        closedElevation: 6,
        openBuilder: (_, _) => ChangeNotifierProvider.value(value: vm, child: const RoomFormScreen()),
        closedBuilder: (_, open) => _Tappable(
          onTap: open,
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add, color: Colors.white),
                SizedBox(width: 8),
                Text(
                  'Nouvelle pièce',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bannière d'accueil : la pièce en 3D et le bouton pour créer la sienne.
class _HeroBanner extends StatelessWidget {
  final VoidCallback onStart;
  const _HeroBanner({required this.onStart});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 168,
      margin: const EdgeInsets.fromLTRB(20, 8, 20, 6),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: AppGradients.hero,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(color: AppColors.primary.withValues(alpha: 0.35), blurRadius: 18, offset: const Offset(0, 8)),
        ],
      ),
      child: Stack(
        children: [
          Positioned(right: -18, top: 8, bottom: 8, child: Image.asset('assets/images/room_art.png', width: 220)),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 0, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Créez votre\nespace idéal',
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800, height: 1.15),
                ),
                const SizedBox(height: 4),
                const Text('en 3D et en 360°', style: TextStyle(color: Colors.white, fontSize: 12.5)),
                const Spacer(),
                Material(
                  color: Colors.white,
                  shape: const StadiumBorder(),
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: onStart,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Text(
                        'Commencer  →',
                        style: TextStyle(color: AppColors.primaryDark, fontWeight: FontWeight.w800, fontSize: 12.5),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final RoomsViewModel vm;
  const _SummaryCard({required this.vm});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(color: AppColors.primary.withValues(alpha: 0.14), blurRadius: 16, offset: const Offset(0, 6)),
        ],
      ),
      child: Row(
        children: [
          Expanded(child: _stat('Pièces', '${vm.rooms.length}')),
          Container(width: 1, height: 30, color: AppColors.peach),
          Expanded(child: _stat('Budget total', _money.format(vm.totalBudget))),
        ],
      ),
    );
  }

  Widget _stat(String label, String value) => Column(
    children: [
      Text(
        value,
        style: const TextStyle(color: AppColors.primary, fontSize: 19, fontWeight: FontWeight.w800),
      ),
      Text(label, style: TextStyle(color: AppColors.night.withValues(alpha: 0.6), fontSize: 12)),
    ],
  );
}

class _RoomCard extends StatelessWidget {
  final Room room;
  const _RoomCard({required this.room});

  @override
  Widget build(BuildContext context) {
    final vm = context.read<RoomsViewModel>();
    return OpenContainer(
      transitionDuration: const Duration(milliseconds: 500),
      closedElevation: 0,
      closedColor: AppColors.surface,
      openColor: AppColors.background,
      closedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      openBuilder: (_, _) => ChangeNotifierProvider.value(
        value: vm,
        child: RoomDetailScreen(room: room),
      ),
      closedBuilder: (_, open) => _Tappable(
        onTap: open,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  RoomCover(room: room),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20)),
                      child: Text('${room.type.emoji} ${room.type.label}', style: const TextStyle(fontSize: 11)),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    room.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.night),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${room.dimensionsLabel} · ${room.areaM2.toStringAsFixed(1)} m²',
                    style: TextStyle(color: AppColors.muted, fontSize: 11.5),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _money.format(room.budget),
                    style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Zone cliquable avec effet d'encre. Le `Material` transparent est nécessaire pendant
/// l'animation d'ouverture (OpenContainer), sinon Flutter signale « No Material widget found ».
class _Tappable extends StatelessWidget {
  final VoidCallback onTap;
  final Widget child;
  const _Tappable({required this.onTap, required this.child});

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: InkWell(onTap: onTap, child: child),
  );
}
