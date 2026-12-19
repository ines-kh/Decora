import 'package:flutter/material.dart';

import '../../core/utils/validators.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/photo_picker.dart';
import '../../viewmodels/profile_viewmodel.dart';

/// Actions de compte partagées entre le profil et les paramètres.
Future<void> changeProfilePhoto(BuildContext context, ProfileViewModel vm) async {
  final file = await pickImage(context);
  if (file == null || !context.mounted) return;
  final ok = await vm.updatePhoto(file);
  if (context.mounted) showAppSnack(context, ok ? 'Photo mise à jour.' : vm.errorMessage!, error: !ok);
}

Future<void> editProfileName(BuildContext context, ProfileViewModel vm) async {
  final controller = TextEditingController(text: vm.user?.displayName);
  final formKey = GlobalKey<FormState>();
  final name = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Modifier le nom'),
      content: Form(
        key: formKey,
        child: TextFormField(
          controller: controller,
          autofocus: true,
          validator: Validators.name,
          decoration: const InputDecoration(labelText: 'Nom complet'),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
        FilledButton(
          onPressed: () {
            if (formKey.currentState!.validate()) Navigator.pop(ctx, controller.text.trim());
          },
          child: const Text('Enregistrer'),
        ),
      ],
    ),
  );
  if (name == null || !context.mounted) return;
  final ok = await vm.updateName(name);
  if (context.mounted) showAppSnack(context, ok ? 'Nom mis à jour.' : vm.errorMessage!, error: !ok);
}
