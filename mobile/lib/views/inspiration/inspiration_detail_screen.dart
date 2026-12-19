import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/di/locator.dart';
import '../../core/errors/app_exception.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../inspiration/inspirations.dart';
import '../../planner/camera.dart';
import '../../repositories/interfaces/auth_repository.dart';
import '../../repositories/interfaces/item_repository.dart';
import '../../repositories/interfaces/room_repository.dart';
import '../../viewmodels/favorites_viewmodel.dart';
import 'favorite_button.dart';
import 'inspiration_card.dart';

/// Visite à 360° d'un exemple, avec la liste des meubles et le bouton pour le recopier.
class InspirationDetailScreen extends StatefulWidget {
  final Inspiration inspiration;

  /// Recopie l'exemple dans les pièces de l'utilisateur (remplaçable dans les tests).
  final Future<void> Function(Inspiration)? onCopy;
  const InspirationDetailScreen({super.key, required this.inspiration, this.onCopy});

  @override
  State<InspirationDetailScreen> createState() => _InspirationDetailScreenState();
}

class _InspirationDetailScreenState extends State<InspirationDetailScreen> {
  late final OrbitCamera _camera = inspirationCamera(widget.inspiration);
  double _lastScale = 1;
  bool _copying = false;

  Inspiration get s => widget.inspiration;

  Future<void> _copyToFirestore(Inspiration s) async {
    final uid = locator<AuthRepository>().currentUser!.uid;
    await s.copyTo(uid, locator<RoomRepository>(), locator<ItemRepository>());
  }

  Future<void> _copy() async {
    setState(() => _copying = true);
    try {
      await (widget.onCopy ?? _copyToFirestore)(s);
      if (!mounted) return;
      showAppSnack(context, 'Pièce ajoutée à « Pièces », avec ses meubles en 3D.');
      Navigator.pop(context);
    } catch (e) {
      if (mounted) showAppSnack(context, AppException.from(e).message, error: true);
    } finally {
      if (mounted) setState(() => _copying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final money = NumberFormat.decimalPattern('fr_FR');
    return Scaffold(
      appBar: AppBar(
        title: Text(s.title),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(child: FavoriteButton(favoriteKey: FavoritesViewModel.inspirationKey(s.id))),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 6,
            child: ColoredBox(
              color: const Color(0xFFFFEFE0),
              child: Listener(
                onPointerSignal: (e) {
                  if (e is PointerScrollEvent) setState(() => _camera.zoom(1 - e.scrollDelta.dy * 0.0012));
                },
                child: GestureDetector(
                  onScaleStart: (_) => _lastScale = 1,
                  onScaleUpdate: (d) => setState(() {
                    if (d.pointerCount > 1) {
                      _camera.zoom(d.scale / _lastScale);
                      _lastScale = d.scale;
                    } else {
                      _camera.orbit(d.focalPointDelta.dx, d.focalPointDelta.dy);
                    }
                  }),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: ClipRect(child: CustomPaint(painter: inspirationPainter(s, _camera))),
                      ),
                      Positioned(
                        top: 10,
                        left: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            gradient: AppGradients.hero,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: const Text(
                            '360° · glisse pour tourner',
                            style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
              children: [
                Text(
                  '${s.sizeLabel} · ${s.style} · environ ${money.format(s.budget)} DT',
                  style: const TextStyle(color: AppColors.primaryDark, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                for (final tip in s.tips)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.lightbulb_outline, size: 18, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Expanded(child: Text(tip)),
                      ],
                    ),
                  ),
                const SizedBox(height: 8),
                const Text('Meubles utilisés', style: TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [for (final i in s.items) Chip(label: Text('${i.name} · ${money.format(i.price)} DT'))],
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
              child: PrimaryButton(
                label: 'Ajouter à mes pièces',
                icon: Icons.add_home_outlined,
                loading: _copying,
                onPressed: _copy,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
