import 'package:flutter/material.dart';
import 'package:flutter_3d_controller/flutter_3d_controller.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../game/rewards.dart';
import '../../models/catalog_item.dart';
import 'reward_widgets.dart';

/// Un trophée gagné : le meuble s'affiche en 3D, avec rotation automatique.
class TrophyScreen extends StatefulWidget {
  final Reward reward;
  final CatalogItem? item;

  const TrophyScreen({super.key, required this.reward, required this.item});

  @override
  State<TrophyScreen> createState() => _TrophyScreenState();
}

class _TrophyScreenState extends State<TrophyScreen> {
  final _controller = Flutter3DController();
  bool _loaded = false;
  bool _failed = false;
  bool _rotating = true;

  Reward get reward => widget.reward;

  void _toggleRotation() {
    setState(() => _rotating = !_rotating);
    if (_rotating) {
      _controller.startRotation(rotationSpeed: 25);
    } else {
      _controller.stopRotation();
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = reward.rarity.color;
    final url = widget.item?.model3dUrl;
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: AppColors.night,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: const Text('Mon trophée', style: TextStyle(color: Colors.white)),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.35),
            radius: 1.0,
            colors: [color.withValues(alpha: 0.55), AppColors.night],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                flex: 6,
                child: Stack(
                  children: [
                    if (url != null && !_failed)
                      Flutter3DViewer(
                        src: url,
                        controller: _controller,
                        progressBarColor: color,
                        onLoad: (_) {
                          if (!mounted) return;
                          setState(() => _loaded = true);
                          _controller.startRotation(rotationSpeed: 25);
                        },
                        onError: (_) {
                          if (mounted) setState(() => _failed = true);
                        },
                      )
                    else
                      Center(
                        child: widget.item?.imageUrl != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(24),
                                child: NetImage(widget.item!.imageUrl, width: 240, height: 240),
                              )
                            : Text(reward.emoji, style: const TextStyle(fontSize: 120)),
                      ),
                    if (_loaded)
                      Positioned(
                        right: 16,
                        bottom: 8,
                        child: IconButton.filled(
                          tooltip: _rotating ? 'Arrêter la rotation' : 'Rotation automatique',
                          style: IconButton.styleFrom(backgroundColor: Colors.white, foregroundColor: color),
                          onPressed: _toggleRotation,
                          icon: Icon(_rotating ? Icons.pause : Icons.threed_rotation),
                        ),
                      ),
                    if (_failed)
                      const Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: EdgeInsets.all(8),
                          child: Chip(label: Text('Modèle 3D indisponible hors ligne')),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                flex: 4,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(24, 22, 24, 12),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            RarityChip(reward.rarity),
                            const SizedBox(width: 8),
                            const Icon(Icons.verified_rounded, size: 18, color: AppColors.success),
                            const SizedBox(width: 4),
                            const Text(
                              'Débloqué',
                              style: TextStyle(color: AppColors.success, fontWeight: FontWeight.w700, fontSize: 13),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(reward.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 6),
                        Text(reward.description, style: const TextStyle(color: Colors.black54, height: 1.4)),
                        if (widget.item != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            '${widget.item!.category} · ${widget.item!.style} · ${widget.item!.dimensionsLabel}',
                            style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13),
                          ),
                        ],
                        const SizedBox(height: 10),
                        const Text(
                          'Glisse pour tourner, pince pour zoomer.',
                          style: TextStyle(color: Colors.black45, fontSize: 12),
                        ),
                      ],
                    ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.08),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
