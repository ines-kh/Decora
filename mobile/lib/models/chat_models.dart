/// Un message de la conversation avec l'assistant.
class ChatMessage {
  final int? id;
  final bool fromUser;
  final String content;
  final String? attachmentUrl;
  final String? attachmentType;
  final String? localImagePath; // aperçu local avant que le serveur réponde
  final bool isError;
  final DateTime createdAt;

  const ChatMessage({
    this.id,
    required this.fromUser,
    required this.content,
    this.attachmentUrl,
    this.attachmentType,
    this.localImagePath,
    this.isError = false,
    required this.createdAt,
  });

  bool get hasImage =>
      localImagePath != null || (attachmentType?.startsWith('image/') ?? false) && attachmentUrl != null;

  bool get hasFile => attachmentType != null && !(attachmentType!.startsWith('image/'));

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
        id: (j['id'] as num?)?.toInt(),
        fromUser: j['role'] == 'user',
        content: j['content'] as String? ?? '',
        attachmentUrl: j['attachment_url'] as String?,
        attachmentType: j['attachment_type'] as String?,
        createdAt: DateTime.tryParse(j['created_at'] as String? ?? '')?.toLocal() ?? DateTime.now(),
      );
}

/// Une conversation de l'historique.
class ChatSession {
  final int id;
  final String title;
  final int messages;
  final String? lastMessage;
  final DateTime updatedAt;

  const ChatSession({
    required this.id,
    required this.title,
    required this.messages,
    this.lastMessage,
    required this.updatedAt,
  });

  factory ChatSession.fromJson(Map<String, dynamic> j) => ChatSession(
        id: (j['id'] as num).toInt(),
        title: j['title'] as String? ?? 'Conversation',
        messages: (j['messages'] as num?)?.toInt() ?? 0,
        lastMessage: j['last_message'] as String?,
        updatedAt: DateTime.tryParse(j['updated_at'] as String? ?? '')?.toLocal() ?? DateTime.now(),
      );
}

/// Réponse du serveur à un message.
class ChatReply {
  final int sessionId;
  final String reply;
  const ChatReply({required this.sessionId, required this.reply});
}
