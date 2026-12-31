import 'package:flutter/material.dart';
import 'package:flutter_3d_controller/flutter_3d_controller.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../models/rental_item.dart';

/// Modèle 3D d'un décor, à faire tourner du doigt. La photo sert de repli (pas de modèle ou hors connexion).
class Rental3DView extends StatefulWidget {
  final RentalItem rental;
  const Rental3DView({super.key, required this.rental});

  @override
  State<Rental3DView> createState() => _Rental3DViewState();
}

class _Rental3DViewState extends State<Rental3DView> {
  bool _failed = false;

  @override
  Widget build(BuildContext context) {
    final url = widget.rental.model3dUrl;
    if (url == null || url.isEmpty || _failed) {
      return NetImage(widget.rental.imageUrl, fallbackIcon: Icons.celebration_outlined);
    }
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.soft, AppColors.peach],
        ),
      ),
      child: Flutter3DViewer(
        src: url,
        progressBarColor: AppColors.primary,
        onError: (_) {
          if (mounted) setState(() => _failed = true);
        },
      ),
    );
  }
}

/// Page plein écran pour voir un décor en 3D (espace vendeur et espace client).
class Rental3DScreen extends StatelessWidget {
  final RentalItem rental;
  const Rental3DScreen({super.key, required this.rental});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(rental.name)),
      body: Column(
        children: [
          Expanded(child: Rental3DView(rental: rental)),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              'Fais glisser pour tourner, pince pour zoomer.',
              style: TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
