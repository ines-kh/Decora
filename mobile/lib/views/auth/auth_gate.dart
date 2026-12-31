import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

import '../../core/di/locator.dart';
import '../../models/app_user.dart';
import '../../repositories/interfaces/auth_repository.dart';
import '../home/home_shell.dart';
import '../seller/seller_shell.dart';
import '../onboarding/onboarding_screen.dart';
import '../splash/splash_screen.dart';
import 'login_screen.dart';
import 'verify_email_screen.dart';

/// Choisit l'écran selon l'état de la session Firebase.
/// La session est conservée automatiquement par Firebase au redémarrage.
class AuthGate extends StatefulWidget {
  final bool onboardingSeen;
  const AuthGate({super.key, required this.onboardingSeen});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _auth = locator<AuthRepository>();
  late bool _onboardingSeen = widget.onboardingSeen;
  bool _splashDone = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _splashDone = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AppUser?>(
      stream: _auth.authStateChanges(),
      initialData: _auth.currentUser,
      builder: (context, snapshot) {
        final user = snapshot.data;
        final Widget page;
        final String key;

        if (!_splashDone) {
          page = const SplashScreen();
          key = 'splash';
        } else if (user == null) {
          if (_onboardingSeen) {
            page = const LoginScreen();
            key = 'login';
          } else {
            page = OnboardingScreen(onDone: () => setState(() => _onboardingSeen = true));
            key = 'onboarding';
          }
        } else if (!user.emailVerified && !user.isGoogleAccount) {
          page = const VerifyEmailScreen();
          key = 'verify-${user.uid}';
        } else {
          page = RoleGate(key: ValueKey('role-${user.uid}'), auth: _auth);
          key = 'home-${user.uid}';
        }

        return PageTransitionSwitcher(
          duration: const Duration(milliseconds: 600),
          transitionBuilder: (child, primary, secondary) =>
              FadeThroughTransition(animation: primary, secondaryAnimation: secondary, child: child),
          child: KeyedSubtree(key: ValueKey(key), child: page),
        );
      },
    );
  }
}

/// Lit le rôle du compte puis ouvre l'espace adapté : vendeur ou client.
class RoleGate extends StatefulWidget {
  final AuthRepository auth;
  const RoleGate({super.key, required this.auth});

  @override
  State<RoleGate> createState() => _RoleGateState();
}

class _RoleGateState extends State<RoleGate> {
  late final Future<UserRole> _role = widget.auth.fetchRole();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UserRole>(
      future: _role,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        return (snapshot.data ?? UserRole.client).isSeller ? const SellerShell() : const HomeShell();
      },
    );
  }
}
