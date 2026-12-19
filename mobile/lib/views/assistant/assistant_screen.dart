import 'package:cross_file/cross_file.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_drawer.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/photo_picker.dart';
import '../../services/voice_service.dart';
import '../../core/routing/transitions.dart';
import '../../viewmodels/chat_viewmodel.dart';
import 'chat_bubble.dart';
import 'robot_avatar.dart';
import 'room_analysis_screen.dart';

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
  final _voice = VoiceService();
  XFile? _attachment;
  bool _listening = false;
  int? _speakingIndex;

  @override
  void dispose() {
    _voice.dispose();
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
    if ((text.trim().isEmpty && _attachment == null) || vm.isSending) return;
    if (_listening) _voice.stopListening();
    final file = _attachment;
    _controller.clear();
    setState(() {
      _attachment = null;
      _listening = false;
    });
    final future = vm.send(text, file: file);
    _scrollToEnd();
    await future;
    _scrollToEnd();
  }

  Future<void> _attach() async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.image_outlined),
              title: const Text('Photo (caméra ou galerie)'),
              subtitle: const Text('Pose une question sur une image'),
              onTap: () => Navigator.pop(ctx, 'image'),
            ),
            ListTile(
              leading: const Icon(Icons.description_outlined),
              title: const Text('Document (PDF ou texte)'),
              subtitle: const Text('Pose une question sur un fichier'),
              onTap: () => Navigator.pop(ctx, 'doc'),
            ),
          ],
        ),
      ),
    );
    if (choice == null || !mounted) return;

    XFile? file;
    if (choice == 'image') {
      file = await pickImage(context);
    } else {
      final picked = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: ['pdf', 'txt']);
      file = picked?.xFile;
    }
    if (file == null || !mounted) return;
    if (await file.length() > 8 * 1024 * 1024) {
      if (mounted) showAppSnack(context, 'Le fichier dépasse 8 Mo.', error: true);
      return;
    }
    setState(() => _attachment = file);
  }

  Future<void> _toggleMic() async {
    if (_listening) {
      await _voice.stopListening();
      if (mounted) setState(() => _listening = false);
      return;
    }
    final base = _controller.text.trim();
    final ok = await _voice.startListening(
      onText: (text, _) {
        if (!mounted) return;
        _controller.text = base.isEmpty ? text : '$base $text';
        _controller.selection = TextSelection.collapsed(offset: _controller.text.length);
      },
      onEnd: () {
        if (mounted && _listening) setState(() => _listening = false);
      },
    );
    if (!mounted) return;
    if (ok) {
      setState(() => _listening = true);
    } else {
      showAppSnack(context, 'Micro indisponible. Vérifie l\'autorisation dans les réglages.', error: true);
    }
  }

  Future<void> _toggleSpeak(int index, String text) async {
    if (_speakingIndex == index) {
      await _voice.stopSpeaking();
      if (mounted) setState(() => _speakingIndex = null);
      return;
    }
    setState(() => _speakingIndex = index);
    await _voice.speak(
      text,
      onDone: () {
        if (mounted && _speakingIndex == index) setState(() => _speakingIndex = null);
      },
    );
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
        title: const Text('Assistant'),
        leading: const AppMenuButton(),
        leadingWidth: 64,
        actions: [
          IconButton(
            tooltip: 'Analyser une pièce',
            icon: const Icon(Icons.camera_enhance_outlined),
            onPressed: () => Navigator.push(context, sharedAxisRoute(const RoomAnalysisScreen())),
          ),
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
                      final m = vm.messages[i];
                      return ChatBubble(
                        message: m,
                        trailing: (m.fromUser || m.isError)
                            ? null
                            : Align(
                                alignment: Alignment.centerLeft,
                                child: IconButton(
                                  tooltip: _speakingIndex == i ? 'Arrêter la lecture' : 'Écouter la réponse',
                                  visualDensity: VisualDensity.compact,
                                  icon: Icon(
                                    _speakingIndex == i ? Icons.stop_circle_outlined : Icons.volume_up_outlined,
                                    color: AppColors.primary,
                                  ),
                                  onPressed: () => _toggleSpeak(i, m.content),
                                ),
                              ),
                      );
                    },
                  ),
          ),
          _InputBar(
            controller: _controller,
            sending: vm.isSending,
            listening: _listening,
            attachment: _attachment,
            onSend: _send,
            onAttach: _attach,
            onMic: _toggleMic,
            onClearAttachment: () => setState(() => _attachment = null),
          ),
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
        const Center(child: RobotAvatar()).animate().scale(curve: Curves.easeOutBack, duration: 600.ms),
        const SizedBox(height: 18),
        Text(
          'Ton designer d\'intérieur\npersonnalisé',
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
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              elevation: 2,
              shadowColor: AppColors.primary.withValues(alpha: 0.2),
              child: ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                leading: const Icon(Icons.lightbulb_outline, color: AppColors.primary),
                title: Text(e.$2, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                onTap: () => onPick(e.$2),
              ),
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
  final bool listening;
  final XFile? attachment;
  final VoidCallback onSend;
  final VoidCallback onAttach;
  final VoidCallback onMic;
  final VoidCallback onClearAttachment;

  const _InputBar({
    required this.controller,
    required this.sending,
    required this.listening,
    required this.attachment,
    required this.onSend,
    required this.onAttach,
    required this.onMic,
    required this.onClearAttachment,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
        decoration: BoxDecoration(
          color: AppColors.background,
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, -2)),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (attachment != null)
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(left: 8, bottom: 6),
                  child: InputChip(
                    avatar: const Icon(Icons.attach_file, size: 18),
                    label: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 220),
                      child: Text(attachment!.name, overflow: TextOverflow.ellipsis),
                    ),
                    onDeleted: onClearAttachment,
                  ),
                ),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                IconButton(
                  tooltip: 'Joindre un fichier',
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: sending ? null : onAttach,
                ),
                Expanded(
                  child: TextField(
                    controller: controller,
                    minLines: 1,
                    maxLines: 4,
                    maxLength: 2000,
                    textInputAction: TextInputAction.newline,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: listening ? 'Je t\'écoute…' : 'Écris ta question…',
                      counterText: '',
                    ),
                  ),
                ),
                IconButton(
                  tooltip: listening ? 'Arrêter la dictée' : 'Dicter',
                  icon: Icon(listening ? Icons.mic : Icons.mic_none, color: listening ? AppColors.error : null),
                  onPressed: sending ? null : onMic,
                ),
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
