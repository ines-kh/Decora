import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/waves.dart';
import '../../core/di/locator.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../repositories/interfaces/auth_repository.dart';
import '../../viewmodels/auth_viewmodel.dart';

/// Attend que l'utilisateur clique sur le lien reçu par email.
/// Vérifie automatiquement toutes les 3 secondes.
class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  Timer? _checkTimer;
  Timer? _cooldownTimer;
  int _cooldown = 0;

  @override
  void initState() {
    super.initState();
    _checkTimer = Timer.periodic(const Duration(seconds: 3), (_) => _check(silent: true));
  }

  @override
  void dispose() {
    _checkTimer?.cancel();
    _cooldownTimer?.cancel();
    super.dispose();
  }

  Future<void> _check({bool silent = false}) async {
    final verified = await context.read<AuthViewModel>().checkEmailVerified();
    // Si vérifié, l'AuthGate bascule automatiquement vers l'accueil.
    if (!verified && !silent && mounted) {
      showAppSnack(context, "Ton email n'est pas encore vérifié.", error: true);
    }
  }

  Future<void> _resend() async {
    final vm = context.read<AuthViewModel>();
    final ok = await vm.resendVerification();
    if (!mounted) return;
    if (ok) {
      showAppSnack(context, 'Email de vérification renvoyé.');
      setState(() => _cooldown = 60);
      _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (_cooldown <= 1) t.cancel();
        if (mounted) setState(() => _cooldown--);
      });
    } else {
      showAppSnack(context, vm.errorMessage!, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = locator<AuthRepository>().currentUser?.email ?? '';
    return Scaffold(
      body: WavesBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.mark_email_unread_rounded, size: 100, color: AppColors.primary)
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .moveY(begin: 0, end: -10, duration: 1200.ms, curve: Curves.easeInOut),
                const SizedBox(height: 24),
                Text(
                  'Vérifie ton email',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                Text.rich(
                  TextSpan(
                    children: [
                      const TextSpan(text: 'Un lien de confirmation a été envoyé à\n'),
                      TextSpan(
                        text: email,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const TextSpan(text: '\nClique dessus puis reviens ici.'),
                    ],
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade700, height: 1.5),
                ),
                const SizedBox(height: 24),
                const Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))),
                const SizedBox(height: 8),
                Text(
                  'En attente de vérification…',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
                const SizedBox(height: 28),
                ElevatedButton(onPressed: () => _check(), child: const Text("J'ai vérifié mon email")),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _cooldown > 0 ? null : _resend,
                  child: Text(_cooldown > 0 ? 'Renvoyer dans $_cooldown s' : "Renvoyer l'email"),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => context.read<AuthViewModel>().signOut(),
                  child: const Text('Utiliser un autre compte'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
