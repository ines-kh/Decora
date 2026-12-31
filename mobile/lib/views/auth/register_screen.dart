import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/waves.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/common_widgets.dart';
import '../../models/app_user.dart';
import '../../viewmodels/auth_viewmodel.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  double _strength = 0;
  UserRole _role = UserRole.client;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final vm = context.read<AuthViewModel>();
    final ok = await vm.signUp(_name.text, _email.text, _password.text, role: _role);
    if (!mounted) return;
    if (ok) {
      showAppSnack(context, 'Compte créé ! Un email de vérification a été envoyé.');
      // L'AuthGate affiche maintenant l'écran de vérification.
      Navigator.of(context).popUntil((r) => r.isFirst);
    } else {
      showAppSnack(context, vm.errorMessage!, error: true);
    }
  }

  Color get _strengthColor {
    if (_strength < 0.4) return AppColors.error;
    if (_strength < 0.7) return Colors.orange;
    return AppColors.success;
  }

  String get _strengthLabel {
    if (_password.text.isEmpty) return '';
    if (_strength < 0.4) return 'Faible';
    if (_strength < 0.7) return 'Moyen';
    return 'Fort';
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<AuthViewModel>().isLoading;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('Créer un compte'), backgroundColor: Colors.transparent),
      body: WavesBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Bienvenue sur Decora ✨',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text('Quelques infos et on commence.', style: TextStyle(color: AppColors.muted)),
                  const SizedBox(height: 24),
                  Text(
                    'Je suis…',
                    style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<UserRole>(
                    segments: [
                      for (final r in UserRole.values)
                        ButtonSegment(
                          value: r,
                          label: Text(r.label),
                          icon: Icon(r.isSeller ? Icons.storefront_outlined : Icons.person_outline),
                        ),
                    ],
                    selected: {_role},
                    onSelectionChanged: (s) => setState(() => _role = s.first),
                  ),
                  const SizedBox(height: 6),
                  Text(_role.description, style: TextStyle(color: AppColors.muted, fontSize: 12)),
                  const SizedBox(height: 18),
                  AppTextField(
                    controller: _name,
                    label: 'Nom complet',
                    icon: Icons.person_outline,
                    validator: Validators.name,
                  ),
                  const SizedBox(height: 14),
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
                    validator: Validators.password,
                    onChanged: (v) => setState(() => _strength = Validators.passwordStrength(v)),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: _strength),
                            duration: const Duration(milliseconds: 300),
                            builder: (_, value, _) => LinearProgressIndicator(
                              value: value,
                              minHeight: 6,
                              color: _strengthColor,
                              backgroundColor: AppColors.peach,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 48,
                        child: Text(
                          _strengthLabel,
                          style: TextStyle(color: _strengthColor, fontWeight: FontWeight.w600, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: _confirm,
                    label: 'Confirmer le mot de passe',
                    icon: Icons.lock_reset_outlined,
                    isPassword: true,
                    textInputAction: TextInputAction.done,
                    validator: (v) => Validators.confirmPassword(v, _password.text),
                    onSubmitted: (_) => _register(),
                  ),
                  const SizedBox(height: 28),
                  PrimaryButton(label: "S'inscrire", loading: loading, onPressed: _register),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Déjà un compte ?'),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Se connecter', style: TextStyle(fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ].animate(interval: 50.ms).fadeIn(duration: 300.ms).slideX(begin: 0.08),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
