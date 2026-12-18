import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../viewmodels/chat_viewmodel.dart';
import 'chat_bubble.dart';

const _suggestions = [
  'Comment agrandir visuellement une petite chambre ?',
  'Quelles couleurs associer à un mur vert sauge ?',
  'Idées pour aménager un coin bureau dans 3 m²',
  'Comment bien éclairer un salon sans lumière naturelle ?',
];

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _send([String? preset]) async {
    final vm = context.read<ChatViewModel>();
    final text = preset ?? _controller.text;
    if (text.trim().isEmpty || vm.isSending) return;
    _controller.clear();
    final future = vm.send(text);
    _scrollToEnd();
    await future;
    _scrollToEnd();
  }

  Future<void> _openHistory() async {
    final vm = context.read<ChatViewModel>();
    vm.loadSessions();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ChangeNotifierProvider.value(value: vm, child: const _HistorySheet()),
    );
    _scrollToEnd();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ChatViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Assistant Decora'),
        actions: [
          IconButton(tooltip: 'Historique', icon: const Icon(Icons.history), onPressed: _openHistory),
          IconButton(
            tooltip: 'Nouvelle conversation',
            icon: const Icon(Icons.add_comment_outlined),
            onPressed: vm.isEmpty ? null : vm.newChat,
          ),
        ],
      ),
      body: Column(
        children: [
          if (vm.isLoading) const LinearProgressIndicator(minHeight: 2),
          Expanded(
            child: vm.isEmpty
                ? _EmptyChat(onPick: _send)
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    itemCount: vm.messages.length + (vm.isSending ? 1 : 0),
                    itemBuilder: (_, i) {
                      if (i == vm.messages.length) return const TypingIndicator();
                      return ChatBubble(message: vm.messages[i]);
                    },
                  ),
          ),
          _InputBar(controller: _controller, sending: vm.isSending, onSend: _send),
        ],
      ),
    );
  }
}

class _EmptyChat extends StatelessWidget {
  final ValueChanged<String> onPick;
  const _EmptyChat({required this.onPick});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 16),
        Center(
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.12), shape: BoxShape.circle),
            child: const Icon(Icons.auto_awesome_rounded, size: 52, color: AppColors.primary),
          ).animate().scale(curve: Curves.easeOutBack, duration: 600.ms),
        ),
        const SizedBox(height: 18),
        Text(
          'Ton designer d\'intérieur',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          'Pose-moi tes questions sur la déco, les couleurs, le rangement ou le budget.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey.shade600),
        ),
        const SizedBox(height: 24),
        ..._suggestions.indexed.map(
          (e) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ActionChip(
              avatar: const Icon(Icons.lightbulb_outline, size: 18, color: AppColors.primary),
              label: Text(e.$2, softWrap: true),
              padding: const EdgeInsets.all(10),
              onPressed: () => onPick(e.$2),
            ).animate().fadeIn(delay: (150 * e.$1).ms).slideX(begin: 0.1),
          ),
        ),
      ],
    );
  }
}

class _InputBar extends StatelessWidget {
  final TextEditingController controller;
  final bool sending;
  final VoidCallback onSend;

  const _InputBar({required this.controller, required this.sending, required this.onSend});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        decoration: BoxDecoration(
          color: AppColors.background,
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, -2)),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 4,
                maxLength: 2000,
                textInputAction: TextInputAction.newline,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(hintText: 'Écris ta question…', counterText: ''),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              tooltip: 'Envoyer',
              style: IconButton.styleFrom(backgroundColor: AppColors.primary, minimumSize: const Size(48, 48)),
              onPressed: sending ? null : onSend,
              icon: sending
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.send_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

final _dateFormat = DateFormat('d MMM · HH:mm', 'fr_FR');

class _HistorySheet extends StatelessWidget {
  const _HistorySheet();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ChatViewModel>();
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.7,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(
              'Historique',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(
            child: vm.loadingSessions
                ? ListView.builder(
                    itemCount: 4,
                    itemBuilder: (_, _) => const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      child: ShimmerBox(height: 64, radius: 14),
                    ),
                  )
                : vm.sessions.isEmpty
                ? const EmptyState(
                    icon: Icons.chat_bubble_outline,
                    title: 'Aucune conversation',
                    message: 'Tes conversations avec l\'assistant apparaîtront ici.',
                  )
                : ListView.builder(
                    itemCount: vm.sessions.length,
                    itemBuilder: (context, i) {
                      final s = vm.sessions[i];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                          child: const Icon(Icons.chat_bubble_outline, color: AppColors.primary, size: 20),
                        ),
                        title: Text(s.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text('${_dateFormat.format(s.updatedAt)} · ${s.messages} messages'),
                        selected: s.id == vm.sessionId,
                        onTap: () async {
                          final ok = await vm.openSession(s.id);
                          if (!context.mounted) return;
                          if (ok) {
                            Navigator.pop(context);
                          } else {
                            showAppSnack(
                              context,
                              vm.errorMessage ?? 'Impossible d\'ouvrir la conversation.',
                              error: true,
                            );
                          }
                        },
                        trailing: IconButton(
                          tooltip: 'Supprimer',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () async {
                            final yes = await confirmDialog(
                              context,
                              title: 'Supprimer la conversation ?',
                              message: '« ${s.title} » sera supprimée définitivement.',
                              confirmLabel: 'Supprimer',
                              destructive: true,
                            );
                            if (yes) await vm.deleteSession(s.id);
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
