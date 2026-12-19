import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../assistant/robot_avatar.dart';

const _faq = [
  (
    'Comment créer une pièce ?',
    'Sur l\'accueil, touche « Commencer » ou « Nouvelle pièce », puis saisis le type, les dimensions, le budget et le style.',
  ),
  (
    'Comment placer les meubles en 3D ?',
    'Ouvre la pièce puis « Voir ma pièce en 3D ». Ajoute un meuble depuis le plateau, glisse-le, et fais tourner la vue à 360°.',
  ),
  (
    'Comment utiliser une inspiration ?',
    'Ouvre un exemple puis « Ajouter à mes pièces » : la pièce est créée chez toi avec ses meubles placés.',
  ),
  (
    'Comment enregistrer un favori ?',
    'Touche le cœur d\'un meuble ou d\'une inspiration. Retrouve-le dans Profil → Mes favoris.',
  ),
];

/// Aide : questions fréquentes et accès à l'assistant.
class HelpScreen extends StatelessWidget {
  final VoidCallback? onChat;
  const HelpScreen({super.key, this.onChat});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Aide & Support')),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        const Center(child: RobotAvatar(size: 120)),
        const SizedBox(height: 12),
        const Text(
          'Comment pouvons-nous vous aider ?',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 16),
        for (final (question, answer) in _faq)
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            clipBehavior: Clip.antiAlias,
            child: ExpansionTile(
              shape: const Border(),
              iconColor: AppColors.primary,
              leading: const Icon(Icons.help_outline, color: AppColors.primary),
              title: Text(question, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              children: [Text(answer)],
            ),
          ),
        if (onChat != null) ...[
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: onChat,
            icon: const Icon(Icons.chat_bubble_outline),
            label: const Text('Chat avec l\'assistant'),
          ),
        ],
      ],
    ),
  );
}
