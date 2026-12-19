import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/waves.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/common_widgets.dart';
import '../../viewmodels/auth_viewmodel.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final vm = context.read<AuthViewModel>();
    final ok = await vm.sendPasswordReset(_email.text);
    if (!mounted) return;
    if (ok) {
      setState(() => _sent = true);
    } else {
      showAppSnack(context, vm.errorMessage!, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<AuthViewModel>().isLoading;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('Mot de passe oublié'), backgroundColor: Colors.transparent),
      body: WavesBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              child: _sent ? _buildSent(context) : _buildForm(context, loading),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context, bool loading) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(
            Icons.lock_reset_rounded,
            size: 80,
            color: AppColors.primary,
          ).animate().rotate(begin: -0.1, duration: 500.ms).fadeIn(),
          const SizedBox(height: 20),
          const Text(
            'Saisis ton email : nous t\'enverrons un lien pour choisir un nouveau mot de passe.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          AppTextField(
            controller: _email,
            label: 'Email',
            icon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            validator: Validators.email,
            onSubmitted: (_) => _send(),
          ),
          const SizedBox(height: 24),
          PrimaryButton(label: 'Envoyer le lien', icon: Icons.send_rounded, loading: loading, onPressed: _send),
        ],
      ),
    );
  }

  Widget _buildSent(BuildContext context) {
    return Column(
      key: const ValueKey('sent'),
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(
          Icons.mark_email_read_rounded,
          size: 96,
          color: AppColors.success,
        ).animate().scale(curve: Curves.easeOutBack, duration: 600.ms),
        const SizedBox(height: 20),
        Text(
          'Email envoyé !',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        Text(
          'Si un compte existe pour ${_email.text.trim()}, tu recevras un lien de réinitialisation. '
          'Pense à vérifier tes spams.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey.shade700),
        ),
        const SizedBox(height: 32),
        ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Retour à la connexion')),
      ],
    );
  }
}
