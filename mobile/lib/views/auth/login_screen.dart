import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/waves.dart';
import '../../core/routing/transitions.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/common_widgets.dart';
import '../../viewmodels/auth_viewmodel.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _googleLoading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final vm = context.read<AuthViewModel>();
    final ok = await vm.signIn(_email.text, _password.text);
    if (!ok && mounted) showAppSnack(context, vm.errorMessage!, error: true);
  }

  Future<void> _google() async {
    setState(() => _googleLoading = true);
    final vm = context.read<AuthViewModel>();
    final ok = await vm.signInWithGoogle();
    if (!mounted) return;
    setState(() => _googleLoading = false);
    if (!ok && vm.errorMessage != null) showAppSnack(context, vm.errorMessage!, error: true);
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<AuthViewModel>().isLoading;
    return Scaffold(
      body: WavesBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const DecoraLogo(size: 76).animate().fadeIn().scale(curve: Curves.easeOutBack),
                    const SizedBox(height: 28),
                    Text(
                      'Bon retour 👋',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text('Connecte-toi pour retrouver tes pièces.', style: TextStyle(color: Colors.grey.shade600)),
                    const SizedBox(height: 24),
                    AppTextField(
                      controller: _email,
                      label: 'Email',
                      icon: Icons.mail_outline,
                      keyboardType: TextInputType.emailAddress,
                      validator: Validators.email,
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _password,
                      label: 'Mot de passe',
                      icon: Icons.lock_outline,
                      isPassword: true,
                      textInputAction: TextInputAction.done,
                      validator: Validators.loginPassword,
                      onSubmitted: (_) => _login(),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => Navigator.push(context, sharedAxisRoute(const ForgotPasswordScreen())),
                        child: const Text('Mot de passe oublié ?'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    PrimaryButton(label: 'Se connecter', loading: loading && !_googleLoading, onPressed: _login),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        const Expanded(child: Divider()),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text('ou', style: TextStyle(color: Colors.grey.shade600)),
                        ),
                        const Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: 20),
                    GoogleButton(loading: _googleLoading, onPressed: loading ? null : _google),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Pas encore de compte ?'),
                        TextButton(
                          onPressed: () => Navigator.push(context, sharedAxisRoute(const RegisterScreen())),
                          child: const Text(
                            "S'inscrire",
                            style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary),
                          ),
                        ),
                      ],
                    ),
                  ].animate(interval: 60.ms).fadeIn(duration: 350.ms).slideY(begin: 0.15),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
