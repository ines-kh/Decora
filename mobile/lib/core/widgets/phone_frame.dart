import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Dans un navigateur, centre l'application dans une colonne de la largeur d'un téléphone
/// (sur un vrai téléphone ou une fenêtre étroite, elle occupe tout l'écran).
class PhoneFrame extends StatelessWidget {
  final Widget child;
  final bool forceWeb;
  const PhoneFrame({super.key, required this.child, this.forceWeb = false});

  static const maxWidth = 480.0;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (!(kIsWeb || forceWeb) || width <= maxWidth + 40) return child;
    return ColoredBox(
      color: const Color(0xFFF7DCC3),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxWidth),
          child: ClipRect(
            child: DecoratedBox(
              decoration: BoxDecoration(
                boxShadow: [BoxShadow(color: AppColors.night.withValues(alpha: 0.25), blurRadius: 40)],
              ),
              child: MediaQuery(
                data: MediaQuery.of(context).copyWith(size: Size(maxWidth, MediaQuery.sizeOf(context).height)),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
