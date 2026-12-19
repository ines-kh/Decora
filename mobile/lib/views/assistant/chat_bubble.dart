import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/picked_image.dart';
import '../../models/chat_models.dart';

/// Bulle d'un message (l'assistant répond en Markdown).
class ChatBubble extends StatelessWidget {
  final ChatMessage message;
  final Widget? trailing; // actions sous la bulle (ex. lecture vocale)

  const ChatBubble({super.key, required this.message, this.trailing});

  @override
  Widget build(BuildContext context) {
    final mine = message.fromUser;
    final bg = message.isError
        ? AppColors.error.withValues(alpha: 0.1)
        : (mine ? AppColors.primary : AppColors.surface);
    final fg = message.isError ? AppColors.error : (mine ? Colors.white : AppColors.textDark);

    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.82),
        child: Column(
          crossAxisAlignment: mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 4),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(mine ? 18 : 4),
                  bottomRight: Radius.circular(mine ? 4 : 18),
                ),
                boxShadow: mine ? null : [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6)],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (message.localImagePath != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: imageFromPath(message.localImagePath!, height: 160, fit: BoxFit.cover),
                      ),
                    )
                  else if (message.hasImage)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: NetImage(message.attachmentUrl, height: 160, width: 220),
                      ),
                    ),
                  if (message.hasFile)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.attach_file, size: 18, color: fg),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              message.attachmentUrl?.split(RegExp(r'[\\/]')).last ?? 'Fichier joint',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: fg, fontWeight: FontWeight.w600, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (message.content.isNotEmpty)
                    mine || message.isError
                        ? Text(message.content, style: TextStyle(color: fg, height: 1.4))
                        : MarkdownBody(
                            data: message.content,
                            selectable: true,
                            styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
                              p: TextStyle(color: AppColors.textDark, height: 1.45, fontSize: 14.5),
                              listBullet: const TextStyle(color: AppColors.primary),
                              strong: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textDark),
                              blockSpacing: 8,
                            ),
                          ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    ).animate().fadeIn(duration: 250.ms).slideY(begin: 0.1);
  }
}

/// Trois points animés pendant que l'assistant réfléchit.
class TypingIndicator extends StatelessWidget {
  const TypingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(
            3,
            (i) =>
                Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                    )
                    .animate(onPlay: (c) => c.repeat(reverse: true), delay: (i * 180).ms)
                    .moveY(begin: 0, end: -5, duration: 400.ms)
                    .fade(begin: 0.4, end: 1, duration: 400.ms),
          ),
        ),
      ),
    );
  }
}
