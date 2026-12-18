import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/connectivity_service.dart';

/// Enveloppe toute l'application : affiche une bannière animée quand le réseau est coupé.
class OfflineBanner extends StatelessWidget {
  final Widget child;
  const OfflineBanner({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final online = context.watch<ConnectivityService>().isOnline;
    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
          height: online ? 0 : MediaQuery.paddingOf(context).top + 34,
          width: double.infinity,
          color: const Color(0xFF424242),
          padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
          child: online
              ? null
              : const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.wifi_off_rounded, color: Colors.white, size: 18),
                    SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Pas de connexion — mode hors ligne',
                        style: TextStyle(color: Colors.white, fontSize: 13, decoration: TextDecoration.none),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
        ),
        Expanded(
          child: online
              ? child
              : MediaQuery.removePadding(context: context, removeTop: true, child: child),
        ),
      ],
    );
  }
}
