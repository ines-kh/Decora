import 'package:cross_file/cross_file.dart';

import '../core/errors/app_exception.dart';
import '../models/chat_models.dart';
import '../repositories/interfaces/ai_repository.dart';
import 'base_viewmodel.dart';

/// Conversation avec l'assistant déco + historique des conversations.
class ChatViewModel extends BaseViewModel {
  final AiRepository _repo;

  ChatViewModel(this._repo);

  final List<ChatMessage> messages = [];
  List<ChatSession> sessions = [];
  int? sessionId;
  bool isSending = false;
  bool loadingSessions = false;

  bool get isEmpty => messages.isEmpty;

  /// Envoie une question. L'aperçu du message apparaît tout de suite,
  /// la réponse est ajoutée quand le serveur répond.
  Future<void> send(String text, {XFile? file}) async {
    final question = text.trim();
    if ((question.isEmpty && file == null) || isSending) return;

    final isImage = file != null && RegExp(r'\.(jpe?g|png|webp)$', caseSensitive: false).hasMatch(file.name);
    messages.add(
      ChatMessage(
        fromUser: true,
        content: question,
        localImagePath: isImage ? file.path : null,
        attachmentType: (file != null && !isImage) ? 'file' : null,
        attachmentUrl: (file != null && !isImage) ? file.name : null,
        createdAt: DateTime.now(),
      ),
    );
    isSending = true;
    clearError();
    safeNotify();

    try {
      final reply = await _repo.sendMessage(message: question, sessionId: sessionId, file: file);
      sessionId = reply.sessionId;
      messages.add(ChatMessage(fromUser: false, content: reply.reply, createdAt: DateTime.now()));
    } catch (e) {
      messages.add(
        ChatMessage(fromUser: false, content: AppException.from(e).message, isError: true, createdAt: DateTime.now()),
      );
    } finally {
      isSending = false;
      safeNotify();
    }
  }

  void newChat() {
    messages.clear();
    sessionId = null;
    clearError();
    safeNotify();
  }

  Future<void> loadSessions() async {
    loadingSessions = true;
    safeNotify();
    try {
      sessions = await _repo.listSessions();
    } catch (e) {
      setError(AppException.from(e).message);
    } finally {
      loadingSessions = false;
      safeNotify();
    }
  }

  Future<bool> openSession(int id) async {
    final ok = await runBusy(() async {
      final loaded = await _repo.getMessages(id);
      messages
        ..clear()
        ..addAll(loaded);
      sessionId = id;
    });
    return ok;
  }

  Future<bool> deleteSession(int id) async {
    final ok = await runBusy(() => _repo.deleteSession(id));
    if (ok) {
      sessions = sessions.where((s) => s.id != id).toList();
      if (sessionId == id) newChat();
      safeNotify();
    }
    return ok;
  }

  Future<String?> transcribe(XFile audio) async {
    String? text;
    final ok = await runBusy(() async => text = await _repo.transcribe(audio));
    return ok ? text : null;
  }
}
